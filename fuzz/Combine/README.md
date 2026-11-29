<!-- SPDX-License-Identifier: Apache-2.0 -->
# The Combine fuzzer

Operator chains plus event sequences (values, completion, failure, demand, cancel), compared by
the log of what the subscriber received (PROMPT.md §7.7). `fuzz/minimize/README.md` states the
batch, the records, the commands, and the regression cases; this file states the operations of a
Combine case, which `Generator.swift` makes and `Interpreter.swift` runs, and what `check.py`
holds the two to.

```
fuzz/Combine/run --seeds <first> <last>           the fuzz run (start it with harness/long-run)
fuzz/minimize/minimize --module Combine <diff file>...
tools/conform --fuzz Combine --check              the self-check, part of `make check`
```

## A case

The interpreter builds one pipeline, attaches one subscriber, and plays the events in order.
Elements are `Int`; the failure is one error type that carries an integer code. Arithmetic wraps.

Setup operations, each read once (the first of its kind), wherever they stand:

| `op` | Members | Meaning |
|---|---|---|
| `source` | `kind`: `passthrough` or `current`; `value` | the upstream: a `PassthroughSubject`, or a `CurrentValueSubject` with that value. Without it: `passthrough` |
| `demand` | `initial`, `each` | what the subscriber requests when it gets its subscription (absent: unlimited; 0: nothing) and what it returns from each element (absent: 0) |

Operators, applied in the order they stand in, each `{"op": "operator", "name": ...}`:

| `name` | Members | The operator |
|---|---|---|
| `map`, `scale` | `k` | `map`: adds `k`, or multiplies by it |
| `filter`, `dropWhile`, `prefixWhile`, `firstWhere`, `lastWhere`, `allSatisfy` | predicate | the operator with the predicate; `allSatisfy` gives 1 or 0 |
| `compactMap` | predicate | keeps the elements the predicate holds for |
| `tryMap` | predicate, `code` | throws the failure `code` for an element the predicate holds for |
| `removeDuplicates`, `first`, `last`, `count`, `min`, `max` | | as named |
| `dropFirst`, `prefix`, `retry` | `count` | as named |
| `outputAt` | `count` | `output(at:)` with that index |
| `reduce`, `scan` | `k` | sums, starting from `k` |
| `replaceEmpty`, `replaceError`, `contains` | `k` | as named; `contains` gives 1 or 0 |
| `catch` | `k` | replaces a failure by `Just` of its code plus `k` |
| `append`, `prepend` | `values` | the sequence overloads |
| `collect` | `count` (absent: all) | `collect`, then the sum of each array |
| `flatMap` | `values`, `count` | each element becomes the publisher of `values` plus the element; `count` is `maxPublishers` (absent: unlimited) |
| `buffer` | `count`, `prefetch`: `keepFull` or `byRequest`, `whenFull`: `dropNewest` or `dropOldest` | `buffer(size:prefetch:whenFull:)` |
| `merge`, `zip`, `combineLatest` | `side` | with a second `PassthroughSubject` of the operator's own, known to the events by the number `side`; `zip` and `combineLatest` give the sum of the pair |

A predicate is `pred`: `lt` (the element is below `k`), `even`, `always`, or `never`.

Events, played in order:

| `op` | Members | What the interpreter does |
|---|---|---|
| `subscribe` | | attaches the subscriber. Without a `subscribe` among the events it is attached before the first event; a second one does nothing |
| `send` | `value`, `to` | sends the element into the upstream, or into the side subject `to` |
| `finish`, `fail` | `code`, `to` | completes the upstream, or the side subject `to`, normally or with the failure `code` |
| `request` | `count` (absent: unlimited) | calls `request(_:)` on the subscription the subscriber got, if it got one |
| `cancel` | | calls `cancel()` on it, if it got one |

An event for a side subject no operator of the chain has does nothing.

The record of a case is its log, an array of strings: `> <op>` before each event, and between
those lines what the subscriber received: `subscription`, `value <element>`, `finished`,
`failure <code>`.

## Valid and boundary cases

One seed in five (seed mod 5 = 4) gives a boundary case, the other four a valid one; the case
says which in `class`.

A valid case has: no `subscribe`; an initial demand that is absent or 1 to 4 and a returned
demand of 0 to 2; counts of 1 to 3 (`outputAt` 0 to 3, `flatMap` 1 to 2, `retry` 0 to 2, or
absent where that is allowed); arrays of 1 to 3 values; requests that are unlimited or 1 to 3; no
number beyond 20 in magnitude; and nothing after the upstream's `finish` or `fail` or after a
`cancel`.

A boundary case is a valid one with one or two of these put in: a count of zero; a huge value
(the greatest and the least `Int`, 2^62, 2^53) sent or as an operand; a huge count; an empty
array; no initial demand; events after the end; events before the subscriber is attached; a
request of zero; a `cancel` with events after it.

## Exclusion rules

An input that ends the simulator's process is not generated (§7.7). The rules are listed at the
head of `Generator.swift`, each with the memo that records the precondition; `check.py` holds
every generated case to them. A fuzz run reports further such inputs as `simulator_crashes`, and
each becomes a rule there.

## The self-check

`check.py` has the generator make the seeds 0 to 999 twice and a range that overlaps them, and
requires: the same cases both times, a case that depends on its seed alone, exactly one boundary
case in five, every valid case within the bounds above and every boundary case beyond them, no
case that breaks an exclusion rule, and every operator and event of the tables above in some
case. It has the interpreter run those cases and a set of fixed cases whose logs are written
out, and requires those logs; and it requires the interpreter to refuse an operator and an
operation it does not know.

## Not here yet

- Scheduling operators (`delay`, `debounce`, `throttle`, `timeout`, `receive(on:)`), `share` and
  the connectable publishers, `switchToLatest`, and more than one subscriber are not generated.
- What the upstream is asked for (the demand an operator passes on, its `cancel`) is not logged;
  only what the subscriber received is.
