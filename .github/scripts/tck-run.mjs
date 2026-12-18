#!/usr/bin/env node
/*
 * tck-run - every test case of the DMN TCK through the transpiled classes.
 *
 * Reads the TCK that tck-fetch.mjs unpacked (default node/tck), and for the
 * compliance levels of .github/tck.json each folder's test files: the model
 * named in a file is loaded with zabaputil_cl_util_dmn=>load( ), the inputs of
 * a test case are built as FEEL values, every result node is evaluated with
 * evaluate_values( ) and compared with the expected value by equals( ). Run
 * `npm run auto_transpile` first.
 *
 * Each test case is
 *   passed         - every result node has the expected value; numbers are
 *                    equal when they differ by no more than 1E-8, as the
 *                    runners of the TCK compare them
 *   failed         - one has not, or the model cannot be loaded
 *   not supported  - the engine reports a message of code UNSUPPORTED or
 *                    PARSE_ERROR (the parser reads S-FEEL; full FEEL comes
 *                    later), or the test case needs what the engine has no
 *                    way to take in yet (an input of a type it lacks, a
 *                    business knowledge model or decision service invoked on
 *                    its own). Such a test case never counts as passed, even
 *                    where the null the engine gives is the value expected.
 *
 *   node .github/scripts/tck-run.mjs [--tck <folder>] [--report <file>]
 *                                    [--summary <file>] [--filter <text>]
 *
 * The report is a JSON file with one entry per test case; the summary a table
 * per compliance level in Markdown. With --check the script exits 1 when fewer
 * test cases pass than the number "passed" of .github/tck.json.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const args = process.argv.slice(2);
const opt = (name, fallback) => (args.includes(name) ? args[args.indexOf(name) + 1] : fallback);
const config = JSON.parse(fs.readFileSync(path.join(ROOT, '.github', 'tck.json'), 'utf8'));
const tck = path.resolve(opt('--tck', path.join(ROOT, 'node', 'tck')));
const reportFile = opt('--report', path.join(ROOT, 'node', 'tck-report.json'));
const summaryFile = opt('--summary', null);
const filter = opt('--filter', '');
const check = args.includes('--check');

const output = path.join(ROOT, 'node', 'output');
if (!fs.existsSync(path.join(output, 'init.mjs'))) {
  console.error('tck-run: run npm run auto_transpile first');
  process.exit(2);
}
if (!fs.existsSync(path.join(tck, 'TestCases'))) {
  console.error(`tck-run: no TCK in ${tck} - run node .github/scripts/tck-fetch.mjs first`);
  process.exit(2);
}

// ---------------------------------------------------------------- XML ----
// enough XML for the test files of the TCK: elements, attributes, text,
// entities, CDATA; comments, declarations and processing instructions skipped
function parseXml(text) {
  const root = { name: '#root', attrs: {}, children: [], text: '' };
  const stack = [root];
  let i = 0;
  const entity = (s) => s.replace(/&(#x[0-9a-fA-F]+|#[0-9]+|lt|gt|amp|quot|apos);/g, (m, e) => {
    if (e[0] === '#') return String.fromCodePoint(e[1] === 'x' ? parseInt(e.slice(2), 16) : parseInt(e.slice(1), 10));
    return { lt: '<', gt: '>', amp: '&', quot: '"', apos: "'" }[e];
  });
  while (i < text.length) {
    if (text.startsWith('<!--', i)) { i = text.indexOf('-->', i) + 3; continue; }
    if (text.startsWith('<![CDATA[', i)) {
      const end = text.indexOf(']]>', i);
      stack[stack.length - 1].text += text.slice(i + 9, end);
      i = end + 3;
      continue;
    }
    if (text.startsWith('<?', i) || text.startsWith('<!', i)) { i = text.indexOf('>', i) + 1; continue; }
    if (text[i] === '<') {
      const end = text.indexOf('>', i);
      const tag = text.slice(i + 1, end);
      i = end + 1;
      if (tag[0] === '/') { stack.pop(); continue; }
      const selfClosing = tag.endsWith('/');
      const body = selfClosing ? tag.slice(0, -1) : tag;
      const name = body.match(/^[^\s/>]+/)[0];
      const attrs = {};
      for (const m of body.matchAll(/([^\s=]+)\s*=\s*("([^"]*)"|'([^']*)')/g)) attrs[m[1]] = entity(m[3] ?? m[4]);
      const node = { name: name.replace(/^.*:/, ''), attrs, children: [], text: '' };
      stack[stack.length - 1].children.push(node);
      if (!selfClosing) stack.push(node);
      continue;
    }
    const next = text.indexOf('<', i);
    const end = next < 0 ? text.length : next;
    stack[stack.length - 1].text += entity(text.slice(i, end));
    i = end;
  }
  return root.children[0];
}
const kids = (node, name) => node.children.filter((c) => c.name === name);
const kid = (node, name) => node.children.find((c) => c.name === name);
const attr = (node, name) => {
  const key = Object.keys(node.attrs).find((k) => k === name || k.endsWith(`:${name}`));
  return key === undefined ? undefined : node.attrs[key];
};

// ---------------------------------------------------- values as text ----
// a value of the test file as the canonical text of zabaputil_cl_util_dmn_value
class Unsupported extends Error {}
const quote = (s) => `"${s.replace(/\\/g, '\\\\').replace(/"/g, '\\"')}"`;
const name = (s) => (/[:,{}[\]"]/.test(s) || s === '' ? quote(s) : s);

function decimal(text) {
  // a number of XML Schema - 1.5, -.5, 1E3, 1.0e-7 - as digits and one dot
  const t = text.trim();
  const m = /^([+-]?)(\d*)(?:\.(\d*))?(?:[eE]([+-]?\d+))?$/.exec(t);
  if (!m || (m[2] === '' && (m[3] ?? '') === '')) throw new Unsupported(`the number ${t}`);
  let digits = (m[2] || '') + (m[3] || '');
  let point = (m[2] || '').length + parseInt(m[4] || '0', 10);
  if (point < 0) { digits = '0'.repeat(-point) + digits; point = 0; }
  if (point > digits.length) digits += '0'.repeat(point - digits.length);
  const int = digits.slice(0, point).replace(/^0+/, '') || '0';
  const frac = digits.slice(point).replace(/0+$/, '');
  const abs = frac ? `${int}.${frac}` : int;
  return m[1] === '-' && abs !== '0' ? `-${abs}` : abs;
}

function valueText(node) {
  // node is a value holder: <value>, <component>, <item>, <expected>, <inputNode>
  const value = kid(node, 'value');
  const components = kids(node, 'component');
  const list = kid(node, 'list');
  if (list) return `[${kids(list, 'item').map(valueText).join(', ')}]`;
  if (components.length) {
    return `{${components.map((c) => `${name(c.attrs.name)}: ${valueText(c)}`).join(', ')}}`;
  }
  if (!value) {
    if (attr(node, 'nil') === 'true') return 'null';
    return 'null';
  }
  if (attr(value, 'nil') === 'true') return 'null';
  // a value that holds structure itself
  if (kid(value, 'list') || kids(value, 'component').length) return valueText(value);
  const type = (attr(value, 'type') || '').replace(/^.*:/, '');
  const text = value.text;
  switch (type) {
    case 'decimal': case 'integer': case 'int': case 'long': case 'short': case 'double': case 'float':
    case 'byte': case 'nonNegativeInteger': case 'positiveInteger': case 'negativeInteger': case 'nonPositiveInteger':
      return decimal(text);
    case 'boolean':
      return text.trim() === 'true' || text.trim() === '1' ? 'true' : 'false';
    case 'date': {
      const t = text.trim();
      if (!/^\d{4}-\d{2}-\d{2}$/.test(t)) throw new Unsupported(`the date ${t}`);
      return `date("${t}")`;
    }
    case 'string': case '':
      return quote(text);
    default:
      throw new Unsupported(`a value of the type xsd:${type}`);
  }
}

// a canonical text read back in JavaScript, to compare numbers the way the
// runners of the TCK do: equal when they differ by no more than 1E-8
function canonical(text) {
  let i = 0;
  const ws = () => { while (/\s/.test(text[i] ?? '')) i += 1; };
  const string = () => {
    let out = '';
    i += 1;
    while (i < text.length && text[i] !== '"') {
      if (text[i] === '\\') i += 1;
      out += text[i];
      i += 1;
    }
    i += 1;
    return out;
  };
  const read = () => {
    ws();
    if (text[i] === '"') return { s: string() };
    if (text[i] === '[') {
      i += 1;
      const items = [];
      ws();
      if (text[i] === ']') { i += 1; return { l: items }; }
      for (;;) {
        items.push(read());
        ws();
        if (text[i++] === ']') return { l: items };
      }
    }
    if (text[i] === '{') {
      i += 1;
      const entries = {};
      ws();
      if (text[i] === '}') { i += 1; return { c: entries }; }
      for (;;) {
        ws();
        let key = '';
        if (text[i] === '"') key = string();
        else { while (text[i] !== ':') key += text[i++]; key = key.trim(); }
        i += 1;
        entries[key] = read();
        ws();
        if (text[i++] === '}') return { c: entries };
      }
    }
    const m = /^(-?\d+(?:\.\d+)?)/.exec(text.slice(i));
    if (m) { i += m[1].length; return { n: m[1] }; }
    const w = /^(null|true|false|date\("[^"]*"\))/.exec(text.slice(i));
    i += w ? w[1].length : 1;
    return { w: w ? w[1] : '?' };
  };
  return read();
}
function near(a, b) {
  if (a.n !== undefined && b.n !== undefined) return Math.abs(Number(a.n) - Number(b.n)) <= 1e-8;
  if (a.l && b.l) return a.l.length === b.l.length && a.l.every((x, k) => near(x, b.l[k]));
  if (a.c && b.c) {
    const keys = Object.keys(a.c);
    return keys.length === Object.keys(b.c).length && keys.every((k) => k in b.c && near(a.c[k], b.c[k]));
  }
  return JSON.stringify(a) === JSON.stringify(b);
}

// ----------------------------------------------------------- the run ----
const init = await import(pathToFileURL(path.join(output, 'init.mjs')).href);
await init.initializeABAP();
const module = async (file) => import(pathToFileURL(path.join(output, 'project', file)).href);
const { zabaputil_cl_util_dmn: dmn } = await module('zabaputil_cl_util_dmn.clas.mjs');
const { zabaputil_cl_util_dmn_value: value } = await module('zabaputil_cl_util_dmn_value.clas.mjs');

const str = (s) => {
  const result = new abap.types.String();
  result.set(s);
  return result;
};
const fromString = async (text) => value.from_string({ text: str(text) });

const results = [];
for (const level of config.levels) {
  const levelDir = path.join(tck, 'TestCases', level);
  for (const folder of fs.readdirSync(levelDir).sort()) {
    if (filter && !folder.includes(filter)) continue;
    const dir = path.join(levelDir, folder);
    if (!fs.statSync(dir).isDirectory()) continue;
    const testFiles = fs.readdirSync(dir).filter((f) => /test.*\.xml$/i.test(f) || /-test-\d+\.xml$/.test(f)).sort();
    for (const testFile of testFiles) {
      let doc;
      try {
        doc = parseXml(fs.readFileSync(path.join(dir, testFile), 'utf8'));
      } catch (e) {
        continue;
      }
      if (!doc || doc.name !== 'testCases') continue;
      const modelName = (kid(doc, 'modelName')?.text || '').trim();
      let model = null;
      let loadError = '';
      try {
        const xml = fs.readFileSync(path.join(dir, modelName), 'utf8');
        model = await dmn.load({ xml: str(xml) });
      } catch (e) {
        loadError = e?.constructor?.name === 'Error' ? e.message : (e?.ms_error?.text?.get?.() ?? String(e?.message ?? e));
        if (!loadError || loadError === 'undefined') loadError = 'the model cannot be loaded';
      }

      for (const testCase of kids(doc, 'testCase')) {
        const entry = {
          level, folder, file: testFile, id: testCase.attrs.id, status: 'passed', reason: '', nodes: [],
        };
        results.push(entry);
        const type = testCase.attrs.type || 'decision';
        if (type !== 'decision') {
          entry.status = 'not supported';
          entry.reason = `a test case of the type ${type}`;
          continue;
        }
        if (!model) {
          entry.status = 'failed';
          entry.reason = `load: ${loadError}`;
          continue;
        }
        // the inputs as one context
        let inputs;
        try {
          const parts = kids(testCase, 'inputNode').map((n) => `${name(n.attrs.name)}: ${valueText(n)}`);
          inputs = await fromString(`{${parts.join(', ')}}`);
        } catch (e) {
          if (!(e instanceof Unsupported)) throw e;
          entry.status = 'not supported';
          entry.reason = `input: ${e.message}`;
          continue;
        }
        for (const resultNode of kids(testCase, 'resultNode')) {
          const node = { name: resultNode.attrs.name, expected: '', actual: '', messages: [] };
          entry.nodes.push(node);
          let expected;
          try {
            const holder = kid(resultNode, 'expected');
            node.expected = holder ? valueText(holder) : 'null';
            expected = await fromString(node.expected);
          } catch (e) {
            if (!(e instanceof Unsupported)) throw e;
            node.status = 'not supported';
            node.reason = `expected: ${e.message}`;
            continue;
          }
          const result = await model.get().evaluate_values({
            decision: str(resultNode.attrs.name),
            t_value: inputs.get().t_entry,
          });
          const actual = result.get().value;
          node.actual = (await actual.get().to_string()).get();
          node.expected = (await expected.get().to_string()).get();
          for (const row of result.get().t_message.array()) {
            const m = row.get();
            node.messages.push(`${m.code.get()} ${m.element.get()}: ${m.text.get()}`);
          }
          const equal = await actual.get().equals({ other: expected });
          const same = equal.get().kind.get() === 'boolean' && equal.get().value_boolean.get() === 'X';
          // the parser reads S-FEEL; a text of full FEEL it cannot read is a
          // construct it does not support - never a pass
          const unsupported = node.messages.some((m) => m.startsWith('UNSUPPORTED ') || m.startsWith('PARSE_ERROR '));
          const close = !same && near(canonical(node.expected), canonical(node.actual));
          // what the engine reports it cannot do is not supported, even where
          // the null it gives happens to be the value expected
          if (unsupported) {
            node.status = 'not supported';
          } else if (resultNode.attrs.errorResult === 'true') {
            node.status = actual.get().kind.get() === 'null' ? 'passed' : 'failed';
          } else {
            node.status = same || close ? 'passed' : 'failed';
          }
        }
        const statuses = entry.nodes.map((n) => n.status);
        if (statuses.includes('not supported')) {
          entry.status = 'not supported';
          entry.reason = entry.nodes.find((n) => n.status === 'not supported').reason
            || entry.nodes.flatMap((n) => n.messages).find((m) => m.startsWith('UNSUPPORTED ') || m.startsWith('PARSE_ERROR ')) || '';
        } else if (statuses.includes('failed') || statuses.length === 0) {
          entry.status = 'failed';
          const bad = entry.nodes.find((n) => n.status === 'failed');
          entry.reason = bad ? `${bad.name}: expected ${bad.expected}, got ${bad.actual}` : 'no result node';
        }
      }
    }
  }
}

// ------------------------------------------------------------ report ----
const levels = {};
for (const r of results) {
  levels[r.level] ??= { 'passed': 0, 'failed': 0, 'not supported': 0, total: 0 };
  levels[r.level][r.status] += 1;
  levels[r.level].total += 1;
}
const total = { 'passed': 0, 'failed': 0, 'not supported': 0, total: 0 };
for (const l of Object.values(levels)) for (const k of Object.keys(total)) total[k] += l[k];

fs.mkdirSync(path.dirname(path.resolve(reportFile)), { recursive: true });
fs.writeFileSync(reportFile, `${JSON.stringify({ commit: config.commit, levels, total, results }, null, 1)}\n`);

const lines = [
  `TCK ${config.commit.slice(0, 8)} (${config.repository}/tree/${config.commit})`,
  '',
  '| Level | Passed | Failed | Not supported | Total |',
  '| --- | ---: | ---: | ---: | ---: |',
  ...Object.entries(levels).map(([l, c]) => `| ${l} | ${c.passed} | ${c.failed} | ${c['not supported']} | ${c.total} |`),
  `| all | ${total.passed} | ${total.failed} | ${total['not supported']} | ${total.total} |`,
];
console.log(lines.join('\n'));
if (summaryFile) fs.appendFileSync(summaryFile, `${lines.join('\n')}\n`);

if (check && total.passed < config.passed) {
  console.error(`tck-run: ${total.passed} test cases pass, .github/tck.json records ${config.passed}`);
  process.exit(1);
}
if (check && total.passed > config.passed) {
  console.log(`tck-run: ${total.passed} test cases pass - raise "passed" in .github/tck.json from ${config.passed}`);
}
