# AGENTS.md

Single source of truth for whoever changes this repository: a decision engine after the OMG
standard DMN (Decision Model and Notation) in plain ABAP - a DMN file read, its decision tables
and FEEL expressions evaluated with data from ABAP, without an add-on, a cloud service or a
rule server. [README.md](README.md) says what the result is, [TODO.md](TODO.md) lists the tasks
it is built by, in their order. Everything is in English: code, comments, commit messages,
documentation.

## The classes

| Object | Name | Contents |
| --- | --- | --- |
| Facade | `zabaputil_cl_util_dmn` | `load( )`, `evaluate( )`, `evaluate_pairs( )`, `evaluate_values( )`, the types of the result |
| Model | `zabaputil_cl_util_dmn_model` | The types of the model |
| Parser | `zabaputil_cl_util_dmn_parse` | The DMN XML into the model |
| Value | `zabaputil_cl_util_dmn_value` | A FEEL value |
| FEEL | `zabaputil_cl_util_dmn_feel` | Parser and evaluator of FEEL expressions and unary tests |
| Decision table | `zabaputil_cl_util_dmn_table` | The rules and the hit policies |
| Graph | `zabaputil_cl_util_dmn_graph` | The decision requirements graph |
| Data | `zabaputil_cl_util_dmn_data` | ABAP data to FEEL values and back |
| Functions | `zabaputil_cl_util_dmn_func` | The standard library of FEEL (phase 4) |
| Date and time | `zabaputil_cl_util_dmn_time` | Date, time, durations (phase 4) |
| Types | `zabaputil_cl_util_dmn_type` | Item definitions (phase 4) |
| Boxed | `zabaputil_cl_util_dmn_boxed` | Boxed expressions (phase 5) |
| Knowledge | `zabaputil_cl_util_dmn_bkm` | Business knowledge models, decision services (phase 6) |
| Validator | `zabaputil_cl_util_dmn_check` | What a model uses that the engine does not support (phase 7) |
| Demo | `zabaputil_cl_util_dmn_demo` | A sample model (phase 8) |
| Context | `zabaputil_cl_util_dmn_context` | Copy of the context class of abap-util/technical-api |
| Exception | `zabaputil_cx_util_dmn_error` | Copy of the exception of abap-util/technical-api |
| System | `zabaputil_cl_util_dmn_sys` | Only if needed - see "Needed in technical-api" |

The names are fixed by TODO.md; do not invent others. A class name has at most 30
characters. The prefix can be swapped as a whole (`npm run rename` checks that every class
still lints after the swap `zabaputil_<type>_util_` -> `znamespace_<type>_`).

## What it needs: the context class

The classes reach the system only through a context class and raise one exception - both
are technical-api's, and this repository carries copies:

| Here | Master in technical-api |
| --- | --- |
| `zabaputil_cl_util_dmn_context` - trimmed to what the classes here name | `zabaputil_cl_util_util_context` |
| `zabaputil_cx_util_dmn_error` | `zabaputil_cx_util_util_error` |

- **The copies are never edited here.** A fix or a method the classes need is made in
  technical-api (with its test there) and taken over with
  `node .github/scripts/vendor-context.mjs <technical-api checkout>`: it keeps the members
  the classes here and their tests name (`zabaputil_cl_util_dmn_context=>name`), the
  `class_constructor` and everything those name in turn, under the names of this
  repository. Then move `commit` in `.github/abap-util.json` to the technical-api commit
  they were taken from.
- Before writing a system call, look it up in technical-api's `API.md` (XML, UTF-8, RTTI,
  numbers are there). Run the script again whenever a class here names a new member of the
  context class - the copy holds only what is named.
- The workflow `sync` checks the copies against that commit with technical-api's
  `sync-check` (a change made only here fails) and reports what its `main` has more.
- Nothing else is a dependency: abapGit installs this repository alone.

### Needed in technical-api

What the classes here need and the context class lacks. Until it is added there (with its
test) and taken over, it lives in ONE class of this repository, `zabaputil_cl_util_dmn_sys`,
one small method per missing call - no system call anywhere else. Each entry names the
signature it should get in technical-api.

- (none yet)

## The work of others

`LICENSES-THIRD-PARTY.txt` lists what of the work of others is **in** this repository, with
its notice and its licence. **Whoever takes something over adds it there in the same
change.**

- **The DMN TCK** ([dmn-tck/tck](https://github.com/dmn-tck/tck), Apache 2.0) is downloaded
  in a workflow at the commit in `.github/tck.json`, its archive checked by sha256, and run.
  **Its files are never committed.** A model a unit test needs is written here, for the test.
- **The DMN standard** (OMG): the behaviour is written from it; its text is not copied into
  code or documentation.
- **No claim of compliance**: the README gives the number of TCK test cases passed, with the
  TCK commit. Never write that the library is compliant with a level of DMN it does not pass
  fully.

## Build & Validation

```bash
npm ci
npm run lint                  # Standard ABAP (v750)
npm run lint:cloud            # ABAP Cloud
npm run rename                # the prefix swap: zabaputil_<type>_util_ -> znamespace_<type>_, 0 issues
npm run auto_transpile        # ABAP -> JS
npm run unit                  # the unit tests in Node.js
npm test                      # all of the above
npm run downport              # rewrites src/ to 7.02 syntax - never commit the result
```

`npm run downport` rewrites `src/` in place: run it on a copy, or restore `src/` with git
afterwards.

CI on every pull request and push to `main`: the lints for Standard ABAP and ABAP Cloud
(`ABAP_STANDARD`, `ABAP_CLOUD`), the rename check (`test_rename`), the transpiled unit tests
twice (`test_unit`: as `main` ships and after the downport, linted at v702), `sync` and
`tck` (the TCK, see below - it fails when fewer test cases pass than `.github/tck.json`
records; a change that raises the number raises it there).
`auto_downport` pushes the downport to the branch `702` on every push to `main`, `ABAP_702`
lints it. Every action is pinned to a commit sha with the tag as a comment.

What runs without an SAP system proves that the code parses, lints and runs under the
transpiler - not that a system activates it. Say which checks ran.

## Rules

1. **Releases**: `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branch `702` is
   generated - never commit to it, never commit downported source to `main`.
2. **Never `RETURNING` together with `EXPORTING` or `CHANGING`** in one method
   (`mix_returning`): it does not compile before 7.40.
3. **No SAP API in the classes** - everything system-specific (XML, the type of a data
   object) goes through `zabaputil_cl_util_dmn_context`; a method it lacks is added in
   technical-api first (see "Needed in technical-api").
4. **No dependency** - abapGit installs this repository alone. What is taken over is a
   renamed copy, listed in `LICENSES-THIRD-PARTY.txt` in the same change.
5. **The TCK is not committed** - see "The work of others".
6. **Behaviour comes from the specification, not from memory**: the FEEL grammar, the hit
   policies, the namespaces. Where the TCK and memory disagree, the TCK decides.
7. **Errors are results**: an expression that cannot be evaluated gives null and a message;
   only `load( )` of a file that is no DMN model raises. Nothing dumps on a model.
8. String literals use backticks; `xsdbool( )`; `NEW #( )`.
9. Every public method has ABAP Doc and a unit test.
10. **One task, one commit**, in the order of TODO.md, the task ticked in the same commit.
    Where a task leaves a choice open, take the simplest that meets its "Done when" and
    write the decision under "Decisions".
11. Do not widen the scope: what README lists under "Not in scope" stays out.
12. No file, comment or commit names who wrote it or how; sample data is made up
    (`ACME GmbH`, `Example AG`).

## Decisions

Choices TODO.md left open, and what was taken.

- **Placeholder of task 0.1**: the facade itself, with a constant `product` (a constant
  called `name` does not transpile - it clashes with the `name` of a JavaScript class).
- **Numbers are `decfloat34`** (task 2.1): the 34 digits of decimal128 that FEEL asks for.
  The transpiler computes them with 34 digits as well; the downport keeps the type.
- **A value is an object** (`zabaputil_cl_util_dmn_value`, task 2.1): lists and contexts nest,
  which a deep structure cannot; the object does not change once it is created.
  `to_string( )` is its canonical text - the TCK runner compares results by it.
- **`xsdbool( )` not as the argument of a method call** in a class whose methods are called
  like functions: the downport to 7.02 fails on it. Assign it to a variable first.
- **ABAP names and FEEL names** (task 2.4): a component of ABAP data matches a name of the
  model when both are equal apart from case, blanks, underscores and hyphens (`ORDER_AMOUNT`
  is `Order Amount`); a component no name matches is named in lower case. The type of a data
  object is decided by `rtti_get_type_kind( )` and `rtti_check_boolean( )` of the context
  class - no RTTI class is named here. A time, bytes and an object reference have no FEEL
  value yet and give null.
- **No rule matches** (task 2.5): the default outputs when a column has one (null for the
  others), else null - for every hit policy, COLLECT with COUNT aside, which counts 0.
  PRIORITY and OUTPUT ORDER rank a value by its position in the output values of its
  column, the first column first; a value they do not list comes last, equal ranks keep the
  order of the rules. Input values and output values are not checked against the inputs and
  outputs yet - that comes with the item definitions (task 4.5).
- **The graph** (task 2.6): a decision sees the input data and decisions it requires, by
  their names, and nothing else. An input data not handed in is null, without a message. A
  decision with a knowledge requirement gives null and `UNSUPPORTED` until business
  knowledge models are built (task 6.1); one without an expression gives null and
  `NO_EXPRESSION`.
- **The facade** (task 2.7): `load( xml )` takes the file as a `string` and returns an
  instance (`CREATE PRIVATE`); `evaluate( )`, `evaluate_pairs( )` and `evaluate_values( )`
  return `ty_s_result` - the value, the decisions on the way and the messages - and never
  raise. The value of a pair is a FEEL expression evaluated without a scope, so a literal
  in practice. An input name matches an input data as an ABAP component does (case, blanks,
  underscores, hyphens aside).
- **One pull request for phases 0 to 3**, one commit per task in it - the owner reviews and
  merges the whole.

## Pitfalls

What a green lint does not catch, found while building - check new code against it.

- **The downport** does not rewrite `xsdbool( )` as the argument of a method call, over a
  generic (`TYPE any`) data object, or over components of an importing structure; nor
  `CONV #( )` where the target type is a method parameter. Assign to a typed variable first,
  write `CONV decfloat34( )`, use `IF`.
- **The downport** cannot move a table expression out of an `ELSEIF` condition.
- **The transpiler** does not write into a table expression (`itab[ id = x ]-field = y`) -
  `ASSIGN itab[ ... ] TO FIELD-SYMBOL(<row>)` first. `DELETE ADJACENT DUPLICATES ...
  COMPARING table_line` fails at run time; the form without `COMPARING` does not.
- **abaplint** cannot type a component of a method call's result in a chain
  (`parse( x )-t_decision[ 2 ]`): assign the result to a variable first.

## The TCK

```bash
npm run tck                   # fetch the TCK (once), transpile, run every test case
node .github/scripts/tck-run.mjs --filter 0004   # one folder; the report is node/tck-report.json
```

`.github/tck.json` pins the commit of [dmn-tck/tck](https://github.com/dmn-tck/tck) and the
sha256 of the archive `git archive --format=tar <commit> TestCases`; `tck-fetch.mjs` checks
it and unpacks into `node/tck` (ignored by git). `tck-run.mjs` runs the compliance levels 2
and 3 through the transpiled classes and sorts every test case:

- **passed** - every result node equals the expected value (`equals( )` of the value class;
  numbers within 1E-8, as the runners of the TCK compare them).
- **failed** - a result node differs, or the model does not load.
- **not supported** - the engine reports `UNSUPPORTED` or `PARSE_ERROR` (the parser reads
  S-FEEL; a text of full FEEL it cannot read is a construct it lacks), or the test case needs
  an input or expected value of a type the engine has no value for yet (time, date and time,
  duration), or a business knowledge model or decision service invoked on its own. **Such a
  test case never counts as passed, even where the null the engine gives is the value
  expected** - a test case of the TCK that expects an error (null) passes only where the
  engine itself decided it.

Measured at TCK commit `83608b156ec261462f55d9826ea11bc44f3d9c7d` (task 3.2):

| Level | Passed | Failed | Not supported | Total |
| --- | ---: | ---: | ---: | ---: |
| compliance-level-2 | 113 | 0 | 3 | 116 |
| compliance-level-3 | 207 | 5 | 3111 | 3323 |
| all | 320 | 5 | 3114 | 3439 |

- The 3 of level 2 not supported: `0009-invocation-arithmetic` (a business knowledge model).
- The 5 failed of level 3: `0082-feel-coercion` (4) and `1157-implicit-conversions` (1) -
  a value converted to the type of its item definition, task 4.5.
- What the TCK found and was fixed on the way: `**` is left-associative and the unary minus
  binds tighter (`-3 ** 2` is 9); `\u` and `\U` escapes with surrogate pairs; an input entry
  whose expression gives a list matches an item of it; the functions of the standard library
  whose names hold blanks are known to the parser, so `get value( )` reports `UNSUPPORTED`
  instead of a parse error.
