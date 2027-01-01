# app-dmn

Evaluate DMN decision tables and FEEL expressions purely in ABAP – business rules without
BRFplus.

> **Status: S-FEEL and decision tables.** The phases 0 to 3 of [TODO.md](TODO.md) are built:
> a DMN file is read, its decision tables, literal expressions in S-FEEL and the decision
> requirements graph are evaluated, and the DMN TCK runs on every pull request. Full FEEL,
> boxed expressions and business knowledge models follow. This file still says what the
> project is going to be; [TODO.md](TODO.md) is the list of tasks it is built by.

## What it is for

A decision model after the OMG standard **DMN** (Decision Model and Notation) holds business
rules as data: decision tables, the expressions in their cells, and which decision needs which
input. It is an XML file, drawn in any DMN modeller - a free web modeller is enough - or
written by hand.

This repository reads such a file and evaluates its decisions with data from ABAP: no add-on,
no cloud service, no rule server. It covers the typical use of BRFplus - decision tables kept
outside the code, changed without changing a program - in a form that runs on ABAP Cloud as
well, where BRFplus is not released as far as is known.

## What it does

- **Read a model**: a DMN file of version 1.3, 1.4 or 1.5 into ABAP data - decisions, input
  data, item definitions, decision tables, literal expressions and which element requires
  which.
- **Decision tables** with every hit policy: UNIQUE, ANY, FIRST, PRIORITY, COLLECT (with SUM,
  MIN, MAX, COUNT or none), RULE ORDER, OUTPUT ORDER - input values, output values and the
  priority they give, default outputs, one or several output columns.
- **FEEL**, the expression language of DMN, in two steps: first **S-FEEL** (simple FEEL), what
  the cells of a decision table use - comparisons, ranges, lists, `not( )`, `-`, simple
  arithmetic; then **full FEEL** - `if`, `for`, `some`, `every`, contexts, lists, filters,
  functions of the standard library, date, time and duration.
- **The decision requirements graph**: a decision that needs another decision or input data
  is evaluated after them, each once.
- **Input from ABAP**: a structure whose components are the input data, or name/value pairs.
  The result comes back as a FEEL value that writes itself into ABAP data.
- **Errors are results, not dumps**: an expression that cannot be evaluated gives null and a
  message, as the standard says. Only a file that is no DMN model at all raises.

```abap
" the model: a decision table "Discount" over the input data "Customer" and "Order Amount"
"
"   U | Customer   | Order Amount | Discount
"   1 | "Business" | >= 1000      | 0.10
"   2 | "Business" | < 1000       | 0.05
"   3 | "Private"  | -            | 0
TYPES:
  BEGIN OF ty_s_order,
    customer     TYPE string,
    order_amount TYPE p LENGTH 15 DECIMALS 2,
  END OF ty_s_order.

DATA(lo_dmn) = zabaputil_cl_util_dmn=>load( lv_xml ).

" input from a structure: a component matches an input data by its name
" (case, blanks, underscores and hyphens aside: ORDER_AMOUNT is "Order Amount")
DATA(ls_result) = lo_dmn->evaluate( decision = `Discount`
                                    input    = VALUE ty_s_order( customer     = `Business`
                                                                 order_amount = `1500.00` ) ).

DATA lv_discount TYPE p LENGTH 5 DECIMALS 2.
ls_result-value->to_abap( CHANGING data = lv_discount ).   " 0.10

" the same with name/value pairs - each value a FEEL literal
ls_result = lo_dmn->evaluate_pairs(
  decision = `Discount`
  t_pair   = VALUE #( ( name = `Customer`     value = `"Business"` )
                      ( name = `Order Amount` value = `1500` ) ) ).

" what went wrong, if anything: a message per cell or decision that could not be evaluated
LOOP AT ls_result-t_message INTO DATA(ls_message).
  " ls_message-severity, -code, -element, -text
ENDLOOP.
```

## How it is built

| Part | Does |
| --- | --- |
| Model | The DMN file as ABAP data, read from the XML |
| Value | A FEEL value: null, number, string, boolean, date and time, duration, list, context, range, function |
| FEEL | The expression language: a parser and an evaluator - S-FEEL first, full FEEL later |
| Decision table | The rules, the hit policies, the default outputs |
| Graph | The order of the decisions and the inputs each one sees |
| Data | ABAP data to FEEL values and back |

### No SAP API in the classes

What is system-specific - reading XML, the type of an ABAP data object - goes through a copy of
the context class of [abap-util/technical-api](https://github.com/abap-util/technical-api),
trimmed to what is needed. The engine - everything outside `src/ui` - needs nothing else.

### The editor and the branches

The editor for decision tables is an abap2UI5 app and gets the package `src/ui` of this
repository. It is the only part that needs something installed first:
[abap2UI5](https://github.com/abap2UI5/abap2UI5), which it runs on, and
[headless-frontend](https://github.com/abap2UI5/headless-frontend), whose simulator
`z2ui5_cl_frontend_sim` its unit tests drive it with - without it the test include of the
editor does not compile. The engine never names the editor.

| Branch | Holds | Needs |
| --- | --- | --- |
| `main` | The engine and the editor | abap2UI5 for the editor, headless-frontend for its unit tests |
| `702` | `main` downported to 7.02 | As `main` |
| `main-non-ui` | The engine alone - `main` without `src/ui` | Nothing: abapGit installs it alone |
| `702-non-ui` | The engine alone, downported - `702` without `src/ui` | Nothing: abapGit installs it alone |

`main` runs on ABAP Cloud and on Standard ABAP from 7.50 on. The other three are generated
from it on every push - install them, do not commit to them.

### Install

With [abapGit](https://abapgit.org), into a package of your choice:

- **The engine and the editor**: install [abap2UI5](https://github.com/abap2UI5/abap2UI5)
  1.152.0 or later and [headless-frontend](https://github.com/abap2UI5/headless-frontend)
  first, then the branch `main` of this repository (the branches `702` of all three on a
  release before 7.50).
- **The engine alone**: the branch `main-non-ui` (`702-non-ui` on a release before 7.50).
  Nothing has to be there before.

## The editor

![The editor: the rules of a decision table, inputs to try them with, and the result](docs/editor.png)

Start it as any abap2UI5 app - `?app_start=` and the class name, appended to the URL of your
abap2UI5 service:

```
https://<host>:<port>/sap/bc/<your_service>?app_start=zabaputil_cl_util_dmn_editor
```

- **Open file** loads a DMN file (versions 1.3 to 1.5); **XML** shows the model as XML and
  takes one pasted in; **Example** brings the small discount model back.
- The table shows one decision table: a row is a rule, a cell is the text of its input entry,
  output entry or annotation - what the DMN file holds, in FEEL. Change the cells, add,
  delete and move rules, set the hit policy and the aggregation. **Decision** chooses the
  table when the model has more than one.
- **Try it** evaluates the decision with the engine: type a FEEL literal for each input
  (`"Business"`, `1500`, `true`), press **Evaluate**, and read the result, the decisions on
  the way and the messages - a cell the engine cannot read shows there.
- **Download** hands out the model as a DMN file.

What it is not: a modeller. It does not add or change columns, decisions, input data or
types, and it does not draw. It works on what the engine reads of a file, so a download is
without the diagram, descriptions, business knowledge models, decision services and
imports - a note above the table says so when a loaded file held one of them. Keep the
original where those matter.

## Checked without an SAP system

- abaplint at 7.50, as ABAP Cloud and downported to 7.02; the ABAP Unit tests under the
  transpiler.
- The engine once more without the editor and without abap2UI5, as the branches
  `main-non-ui` and `702-non-ui` hold it.
- The editor: its view against UI5 1.71 with the abap2UI5 linter, its ABAP Unit tests in the
  transpiled abap2UI5 of the release in `.github/abap2ui5.json`, driven with the simulator
  of headless-frontend at the commit in `.github/headless-frontend.json`.
- **The DMN TCK** (Technology Compatibility Kit, [dmn-tck/tck](https://github.com/dmn-tck/tck),
  Apache 2.0) is the measure: its models and expected results, sorted by compliance level, run
  through the transpiled classes in a workflow on every pull request. Every test case is
  passed, failed or not supported - the last when the engine itself reports a feature it does
  not have. The number is written here with the commit of the TCK it was measured at. The
  library is **not** called compliant with a level of DMN unless it passes every test case of
  that level.

A green run proves that the code parses, lints and evaluates the TCK under the transpiler - not
that a system activates it.

### The TCK today

Measured at TCK commit
[`83608b15`](https://github.com/dmn-tck/tck/tree/83608b156ec261462f55d9826ea11bc44f3d9c7d)
(2026-12-17), under the transpiler:

| Compliance level | Passed | Failed | Not supported | Test cases |
| --- | ---: | ---: | ---: | ---: |
| 2 | 113 | 0 | 3 | 116 |
| 3 | 207 | 5 | 3111 | 3323 |
| all | **320** | 5 | 3114 | 3439 |

Level 2 is not passed fully: its 3 test cases with a business knowledge model are not
supported yet. Level 3 needs full FEEL - most of it is not supported yet. A test case the
engine reports it cannot do counts as not supported, never as passed. The library is not
compliant with any level of DMN.

## The work of others

| What | Licence | How it is used |
| --- | --- | --- |
| The DMN standard (OMG) | Specification | The behaviour is written from it; its text is not copied |
| The DMN TCK | Apache 2.0 | Downloaded at a pinned commit in a workflow and run; **not committed**. The models of the unit tests are this repository's own |
| technical-api | MIT | A renamed copy of its context class and exception |

## Not in scope

- **A modeller** for the whole of DMN - the diagram, boxed expressions. Models are drawn
  elsewhere; the editor of this repository (`src/ui`) changes the rules of decision tables.
- **Storing models** in the system: where the XML comes from - a file, a table, a MIME object -
  is the caller's business.
- **Reading data** from the database inside a decision: the caller hands the input in.
- **The diagram** (DMNDI): shapes and edges are read past, not evaluated.
- **PMML** and other expression languages than FEEL.

## Phases

The numbers are those of [TODO.md](TODO.md).

0. **The repository**: build setup, workflows, the context class. *Built.*
1. **The model**: a DMN file of version 1.3 to 1.5 read into ABAP data. *Built.*
2. **S-FEEL and decision tables**: the cells of decision tables, every hit policy, literal
   expressions in S-FEEL, the decision requirements graph, input from a structure and from
   name/value pairs. *Built.*
3. **The TCK in a workflow**: the report per test case, the number in this file. *Built.*
4. **Full FEEL**: the whole grammar, date, time and duration, the standard library, functions
   and item definitions with type checks.
5. **Boxed expressions**: context, invocation, list, relation, function definition, and the
   conditional, iterator and filter of DMN 1.4 and 1.5.
6. **Business knowledge models and decision services.**
7. **A validator**: what a model uses that the engine does not support, before it is
   evaluated.
8. **Documentation and a demo.**
9. **An editor** for decision tables in abap2UI5, in the package `src/ui`; the branches
   `main-non-ui` and `702-non-ui` are `main` and `702` without it. *Built.*

## Open questions

- **Numbers**: FEEL numbers are decimals of 34 digits. `decfloat34` holds them - is it there on
  every 7.02 the downport is meant for, and how does a result go into a packed number that is
  too short?
- **Names**: FEEL names may hold blanks (`Order Amount`), ABAP names may not. Is matching
  `ORDER_AMOUNT` to `Order Amount` enough, or does a caller need a mapping of its own?
- **Performance**: a model is parsed once per `load( )`. Is a cache across calls needed, and
  where - the caller's or this repository's?
- **Date and time**: FEEL has time zones and durations of days and of months. Which ABAP types
  hold them down to 7.02?
- **Versions**: DMN 1.6 is on its way. Read it as soon as the TCK has it, or wait for the
  release?

## License

MIT - see [LICENSE](LICENSE).
