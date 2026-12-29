# TODO

The tasks this repository is built by, in their order. [README.md](README.md) says what the
result is; this file says how to get there. It is written so that it can be worked through
without further questions.

## How to work with this list

- **One task, one commit.** Tick the task in the same commit.
- **In the order given.** A task may rely on everything above it.
- **Everything is in English**: code, comments, commit messages, documentation.
- **A task is done when its "Done when" holds and `npm test` is green.** Say which checks ran.
  What runs without an SAP system proves that the code parses, lints and runs under the
  transpiler - not that a system activates it.
- **Where a task leaves a choice open**, take the simplest that meets "Done when" and write the
  decision into `AGENTS.md` under "Decisions".
- **Names are fixed here**, see "Names". Do not invent others.
- **Do not widen the scope.** What README lists under "Not in scope" stays out.

## Names

| Object | Name | Contents |
| --- | --- | --- |
| Facade | `zabaputil_cl_util_dmn` | `load( )`, `evaluate( )`, `evaluate_pairs( )`, `evaluate_values( )`, the types of the result |
| Model | `zabaputil_cl_util_dmn_model` | The types of the model: definitions, decisions, input data, item definitions, expressions |
| Parser | `zabaputil_cl_util_dmn_parse` | The DMN XML into the model |
| Value | `zabaputil_cl_util_dmn_value` | A FEEL value: its kind, its content, equality and order, the text it is written as |
| FEEL | `zabaputil_cl_util_dmn_feel` | Parser and evaluator of FEEL expressions and unary tests |
| Decision table | `zabaputil_cl_util_dmn_table` | The rules and the hit policies |
| Graph | `zabaputil_cl_util_dmn_graph` | The decision requirements graph: order, scope, each decision once |
| Data | `zabaputil_cl_util_dmn_data` | ABAP data to FEEL values and back |
| Functions | `zabaputil_cl_util_dmn_func` | The standard library of FEEL (phase 4) |
| Date and time | `zabaputil_cl_util_dmn_time` | Date, time, date and time, durations (phase 4) |
| Types | `zabaputil_cl_util_dmn_type` | Item definitions: type checks and allowed values (phase 4) |
| Boxed | `zabaputil_cl_util_dmn_boxed` | Context, invocation, list, relation, function definition, conditional, iterator, filter (phase 5) |
| Knowledge | `zabaputil_cl_util_dmn_bkm` | Business knowledge models and decision services (phase 6) |
| Validator | `zabaputil_cl_util_dmn_check` | What a model uses that the engine does not support (phase 7) |
| Demo | `zabaputil_cl_util_dmn_demo` | A sample model and the calls to try it with (phase 8) |
| Context | `zabaputil_cl_util_dmn_context` | Copy of the context class of abap-util/technical-api |
| Exception | `zabaputil_cx_util_dmn_error` | Copy of the exception of abap-util/technical-api |
| System | `zabaputil_cl_util_dmn_sys` | Only if needed: what technical-api lacks, until it has it - see `AGENTS.md` |
| Writer | `zabaputil_cl_util_dmn_write` | The model into DMN XML (phase 9) |
| Editor | `zabaputil_cl_util_dmn_editor` | The abap2UI5 app for decision tables, in `src/ui` (phase 9) |

A class name has at most 30 characters. The prefix can be swapped as a whole later
(`npm run rename` checks that every class still lints after the swap) - so build with these.

## Rules that hold for every task

1. `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branches `702`, `main-non-ui`
   and `702-non-ui` are generated. Never commit to them, never commit downported source to
   `main`.
2. Never `RETURNING` together with `EXPORTING` or `CHANGING` in one method.
3. **No SAP API in the classes.** Everything system-specific - XML, the type of a data object -
   goes through `zabaputil_cl_util_dmn_context`. A method it lacks is added in technical-api
   first, with its test there, and then taken over; until then it lives in
   `zabaputil_cl_util_dmn_sys`, listed in `AGENTS.md` under "Needed in technical-api".
4. **No dependency** outside `src/ui`. abapGit installs the branches `main-non-ui` and
   `702-non-ui` - `main` and `702` without the editor - alone. What is taken over is a renamed copy, with its notice in
   `LICENSES-THIRD-PARTY.txt` in the same change. Only the editor in `src/ui` needs abap2UI5,
   and nothing outside `src/ui` names a class of `src/ui`.
5. **The TCK is not committed.** It is downloaded at a pinned commit with the sha256 of its
   archive. The models of the unit tests are this repository's own, written for the test.
6. **Behaviour comes from the specification, not from memory**: the grammar of FEEL, the hit
   policies, the namespaces of the DMN versions. Where the TCK and memory disagree, the TCK
   decides.
7. **Errors are results.** An expression that cannot be evaluated gives null and a message;
   only `load( )` of a file that is no DMN model raises. No method dumps on a model.
8. String literals use backticks; `xsdbool( )`; `NEW #( )`.
9. Every public method has ABAP Doc and a unit test.
10. Never write that the library is compliant with a level of DMN that it does not pass fully.

## 0 - The repository

- [x] **0.1 Build setup.** Take the setup of
  [abap-documents/abap-einvoice](https://github.com/abap-documents/abap-einvoice) as the
  template: `package.json` with its scripts (`lint`, `lint:cloud`, `rename`, `auto_transpile`,
  `unit`, `test`, `downport`), `abaplint.jsonc`, `.github/abaplint/` (ABAP Cloud, 7.02,
  rename), `node/setup/`, `.abapgit.xml`, `.gitignore`.
  *Done when:* `npm ci && npm test` is green with one placeholder class under `src/`.
- [x] **0.2 Workflows.** As abap-einvoice has them: the lints for Standard ABAP and ABAP Cloud,
  the rename check, the transpiled unit tests as `main` ships and after the downport, the push
  of the downport to the branch `702`, the lint of `702`. Every action pinned to a commit sha
  with the tag as a comment.
  *Done when:* all workflows are green on the pull request.
- [x] **0.3 The context class.** Take over `zabaputil_cl_util_dmn_context` and
  `zabaputil_cx_util_dmn_error` as copies from abap-util/technical-api, trimmed to the methods
  the classes here name - with `.github/scripts/vendor-context.mjs`, `.github/abap-util.json`
  and the workflow `sync` as in abap-einvoice. The copies are never edited here.
  *Done when:* the script reproduces the copies, and the sync check fails for a change made
  only here.
- [x] **0.4 `LICENSES-THIRD-PARTY.txt`.** The notice and licence of technical-api for the
  copies, and of abap-einvoice for the setup taken from it.
- [x] **0.5 `AGENTS.md` and `CLAUDE.md`.** `AGENTS.md` is the single source of truth: what the
  repository is, the classes, the rules above, build and validation, the decisions taken.
  `CLAUDE.md` only points to it.

## 1 - The model

- [x] **1.1 The types of the model** in `zabaputil_cl_util_dmn_model`: `ty_s_definitions` with
  name, namespace, the DMN version, and tables of
  - input data (id, name, type reference),
  - decisions (id, name, the variable's type reference, the required decisions and inputs by
    id, the expression),
  - item definitions (name, type reference, allowed values, components - nested by a table of
    their own with a parent),
  - the expression of a decision: its kind (`decisionTable`, `literalExpression`, or the name of
    the element when it is one the engine does not know), the text of a literal expression,
    the decision table.
  - The decision table: hit policy, aggregation, inputs (label, expression, type reference,
    input values), outputs (name, type reference, output values, default output), rules
    (input entries and output entries as text, annotations).

  *Done when:* a test builds a model with `VALUE #( )`.
- [x] **1.2 `zabaputil_cl_util_dmn_parse=>parse( xml )`** returns `ty_s_definitions` from the
  XML (a `string`): definitions, input data, decisions with their information requirements
  (`requiredDecision`, `requiredInput`, `href="#id"`), item definitions, literal expressions
  and decision tables. XML is read only through the context class. Elements the model has no
  place for (the diagram, extension elements, text annotations) are read past.
  *Done when:* tests read models of this repository's own with each element listed.
- [x] **1.3 The versions.** The namespaces of DMN 1.3, 1.4 and 1.5 are recognised, the version
  written into the model; a document whose root is not `definitions` of one of them raises
  `zabaputil_cx_util_dmn_error`. A model with a decision of an unknown expression kind loads;
  the kind is kept for the message at evaluation.
  *Done when:* tests load a model per version and reject a file that is no DMN.

## 2 - S-FEEL and decision tables

- [x] **2.1 `zabaputil_cl_util_dmn_value`.** A FEEL value: kind (null, number, string, boolean,
  date, list, context - more kinds follow in phase 4), factories (`null( )`, `number( )`,
  `string( )`, `boolean( )`, `date( )`, `list( )`, `context( )`), `equals( )` and `compare( )`
  as FEEL defines them (null where they are not defined), and `to_string( )`: the value as a
  canonical text (numbers without trailing zeros, strings quoted, lists in brackets, contexts
  in braces). Numbers are `decfloat34`.
  *Done when:* tests cover every kind, equality across kinds, and the text.
- [x] **2.2 S-FEEL expressions.** `zabaputil_cl_util_dmn_feel=>evaluate( expression scope )`
  parses and evaluates simple expressions: literals (number, string, `true`, `false`, `null`,
  `date("...")`), names - with blanks, resolved against the names in scope - and paths
  (`Applicant.age`), arithmetic (`+ - * / **`, unary minus), comparisons, `and`, `or`,
  `not( )`, parentheses, string concatenation with `+`. Ternary logic for `and`, `or`, `not`.
  An expression outside S-FEEL yields null and a message of code `UNSUPPORTED`; an error
  yields null and a message of its own.
  *Done when:* tests cover each construct, null in every operator, and division by zero.
- [x] **2.3 Unary tests.** `zabaputil_cl_util_dmn_feel=>test( tests input scope )` answers whether
  an input entry matches the input: `-`, a list of positive tests separated by commas, `not(
  ... )`, a comparison with an endpoint (`< 5`, `>= Limit`), an interval (`[1..5]`, `(1..5)`,
  `]1..5[`), a literal or a name compared for equality, `null`.
  *Done when:* tests cover each form, with numbers, strings, booleans and dates.
- [x] **2.4 `zabaputil_cl_util_dmn_data`.** `from_abap( data )` turns ABAP data into a value: a
  number type into a number, a character type into a string, a boolean (`abap_bool` and its
  kin) into a boolean, a date into a date, a structure into a context, a table into a list.
  `to_abap( value CHANGING data )` the other way round. The type of a data object is asked of
  the context class.
  *Done when:* tests convert each type both ways, and a structure with a nested table.
- [x] **2.5 `zabaputil_cl_util_dmn_table=>evaluate( table scope )`.** The input expressions
  evaluated, every rule tested, the hit policy applied: UNIQUE (more than one hit is an error),
  ANY (hits with different outputs are an error), FIRST, PRIORITY (by the order of the output
  values), COLLECT with SUM, MIN, MAX, COUNT or none, RULE ORDER, OUTPUT ORDER. One output
  column gives its value, several give a context. No hit gives the default outputs, else null.
  An input entry that cannot be evaluated makes its rule not match and gives a message.
  *Done when:* a test per hit policy, with one and with several outputs, and a test for the
  defaults.
- [x] **2.6 The graph.** `zabaputil_cl_util_dmn_graph` evaluates a decision after the decisions
  it requires, each once, with the input data and the required decisions in scope by name. A
  cycle or a missing requirement gives null and a message. Literal expressions in S-FEEL are
  evaluated by 2.2; a decision of a kind the engine does not know gives null and a message of
  code `UNSUPPORTED`.
  *Done when:* tests evaluate a chain of three decisions and report a cycle.
- [x] **2.7 The facade.** `zabaputil_cl_util_dmn=>load( xml )` returns an instance;
  `evaluate( decision input )` takes the input from a structure (a component matches an input
  data by its name, case, blanks and underscores aside), `evaluate_pairs( decision t_pair )`
  from name/value pairs whose values are FEEL literals, `evaluate_values( decision t_value )`
  from values. The result holds the value, the values of every decision evaluated on the way,
  and the messages.
  *Done when:* the example of README runs as a test.

## 3 - The TCK in a workflow

- [x] **3.1 `.github/scripts/tck-fetch.mjs`** downloads the TCK at the commit in
  `.github/tck.json` as an archive, checks its sha256 and unpacks it into a folder that git
  ignores.
- [x] **3.2 `.github/scripts/tck-run.mjs`** runs every test case of the compliance levels 2 and
  3 through the transpiled classes: the model loaded, the inputs built as values, each result
  node evaluated and compared with the expected value. Each test case is `passed`, `failed`
  or `not supported` - not supported when the engine reports a message of code `UNSUPPORTED`.
  The report is a JSON file and a summary per level.
  *Done when:* the script runs locally and its numbers are written into `AGENTS.md`.
- [x] **3.3 Workflow `tck.yaml`** on every pull request and push to `main`: fetch, transpile,
  run, the report uploaded as an artifact. The workflow fails when the number of passed test
  cases falls below the one in `.github/tck.json`; a pull request that raises it raises the
  number there.
  *Done when:* the workflow is green, and red for a number set too high.
- [x] **3.4 README**: the number, per compliance level, with the TCK commit it was measured at.

## 4 - Full FEEL

- [ ] **4.1 The grammar.** `if then else`, `for in return`, `some` / `every ... satisfies`,
  `between`, `in`, `instance of`, list literals and filters (`l[item > 3]`, `l[1]`), context
  literals and paths, ranges as values, function invocation with positional and named
  parameters. A name with special characters (`+`, `-`, `/`, `'`) as the standard allows.
- [ ] **4.2 Date and time** in `zabaputil_cl_util_dmn_time`: date, time, date and time with
  and without a zone, days-and-time and years-and-months durations; their literals (`@"..."`),
  arithmetic, comparison and properties (`year`, `hours`, ...).
- [ ] **4.3 The standard library** in `zabaputil_cl_util_dmn_func`: conversion, boolean,
  string, list, numeric, date and time, range, context and sort functions - in that order,
  each group a commit.
- [ ] **4.4 Functions as values**: `function( a, b ) a + b`, closures, functions as parameters
  (`sort( list, function( x, y ) x < y )`).
- [ ] **4.5 Item definitions** in `zabaputil_cl_util_dmn_type`: type references checked on input
  and output, allowed values, structured types and collections; a value that does not conform
  becomes null with a message, as the standard says.

  *Done when (for each task of phase 4):* the TCK number rises, and the test cases it was aimed
  at pass.

## 5 - Boxed expressions

- [ ] **5.1 Context** and **5.2 invocation**.
- [ ] **5.3 List** and **5.4 relation**.
- [ ] **5.5 Function definition** (FEEL; Java and PMML report `UNSUPPORTED`).
- [ ] **5.6 Conditional, iterator, filter** of DMN 1.4 and 1.5.

  *Done when (for each task of phase 5):* a test with a model of this repository's own, and
  the TCK test cases of the expression pass.

## 6 - Business knowledge models and decision services

- [ ] **6.1 Business knowledge models**: knowledge requirements, a BKM invoked from a literal
  expression and by an invocation.
- [ ] **6.2 Decision services**: evaluated on their own (`evaluate_service( )`) and invoked
  like a function.

  *Done when:* tests with models of this repository's own, and the TCK test cases labelled
  "Business Knowledge Model" and "Decision Services" pass or are listed in `AGENTS.md` with
  the reason they do not.

## 7 - The validator

- [ ] **7.1 `zabaputil_cl_util_dmn_check=>check( model )`** lists what a model uses that the
  engine does not support, and what is wrong with it - a requirement to an id that does not
  exist, a cycle, a cell that does not parse - each finding with the element and a text,
  without evaluating anything.
  *Done when:* every TCK model that reports `UNSUPPORTED` at evaluation gets a finding from
  `check( )` before it.

## 8 - Documentation

- [ ] **8.1 README.** Replace the plan by the documentation of what exists: the API, what is
  supported, what is not, the TCK number.
- [ ] **8.2 A demo.** `zabaputil_cl_util_dmn_demo` with a sample model and the calls to try it
  with.
  *Done when:* the demo runs as a unit test.

## 9 - An editor

The editor for decision tables is an abap2UI5 app in the package `src/ui` of this repository
(it was planned as a repository of its own, `app-dmn-editor`, which never held code). `main`
holds the engine and the editor; the branches `main-non-ui` and `702-non-ui` are `main` and
`702` without `src/ui` (task 9.6; one branch `non-ui` until then).

- [x] **9.1 The package and the branch.** The package `src/ui`; `npm run non_ui` removes it;
  the workflow `auto_non_ui` pushes `main` without it to the branch `non-ui` on every push to
  `main`, as `auto_downport` does for `702`; the workflow `test_non_ui` lints the source
  without `src/ui` on every pull request.
  *Done when:* `npm test` is green with the package, and `npm run lint` and
  `npm run lint:cloud` are green without it.
- [x] **9.2 `zabaputil_cl_util_dmn_write=>write( definitions )`** returns the DMN XML of a
  model - in `src/`, part of the engine. What the model does not hold (the diagram,
  descriptions, business knowledge models, decision services, imports) is not written; the
  ABAP Doc says so. The model gains the names of the annotation columns of a decision table
  (`t_annotation`), which a rule's annotation entries belong to.
  *Done when:* for a model of the unit tests, `parse( write( parse( xml ) ) )` equals
  `parse( xml )`, its `t_skipped` aside.
- [x] **9.3 abap2UI5 in the checks.** The lints and the rename check of `main` take abap2UI5
  at the commit pinned in `.github/abap2ui5.json` (`npm run deps`); the unit tests of the
  editor run in the transpiled abap2UI5 of the same release (`npm run unit:ui`, the workflow
  `test_ui`), its view goes through the abap2UI5 linter (`npm run lint:ui`). `test_non_ui`
  and `auto_non_ui` lint without abap2UI5 (`npm run lint:non_ui`), so that a class of the
  engine that names abap2UI5 or the editor fails there; the transpiled unit tests of the
  engine leave `src/ui` out. `LICENSES-THIRD-PARTY.txt` stays as it is - abap2UI5 is
  installed, not copied.
  *Done when:* a class in `src/ui` that implements `z2ui5_if_app` passes every check of `main`,
  and the same class in `src/` fails `test_non_ui`.
- [x] **9.4 The editor**, `zabaputil_cl_util_dmn_editor` in `src/ui`: load a DMN file (or paste
  its XML), choose a decision table, change the cells of its rules, add, remove and move
  rules, set the hit policy and the aggregation, evaluate it with inputs typed in, download
  the XML. It says what it does not keep (the diagram and whatever else the model of the
  engine does not hold). The context copy gains the members the editor names (base64, data
  URL), taken over with the vendor script, which now reads `src/ui` as well.
  *Done when:* the app starts under the transpiled abap2UI5 with the model of the demo, a
  changed cell changes the result of `evaluate( )`, and the downloaded file loads again.
- [x] **9.5 README**: how to install `main` (abap2UI5 first) and `non-ui`, how to start the
  editor, a picture of it.
- [x] **9.6 A branch without the editor for each release line.** `main-non-ui` is `main`
  without `src/ui` (the branch `non-ui` of task 9.1 under its new name, pushed by
  `auto_non_ui`); `702-non-ui` is `702` without `src/ui`, pushed by `auto_downport` right
  after `702`. `npm run lint:non_ui_702` lints downported source without `src/ui` and
  without abap2UI5; `test_non_ui` runs it on every pull request.
  *Done when:* on a copy, the downport without `src/ui` lints with 0 issues at v702, and a
  class of `src/ui` copied into `src/` fails that lint.
- [x] **9.7 The repository's new address.** The repository is `abap2UI5-addons/app-dmn` now;
  `package.json` names the new address.
  *Done when:* no file names the old address of the repository.
- [x] **9.8 The repository's new name inside it.** `app-dmn` instead of `abap-dmn`: the title
  of the README, the package name, the constant `product` of the facade with its test, the
  name in `.abapgit.xml` and in `LICENSES-THIRD-PARTY.txt`; the copyright line of `LICENSE`
  names `abap2UI5-addons`. The classes keep their names, and the links to
  `abap-util/technical-api` stay - that repository did not move.
  *Done when:* `npm test` is green and no file names the repository by its old name.
