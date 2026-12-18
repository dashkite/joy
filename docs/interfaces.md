# Joy Interfaces

This document defines the architectural boundaries for `@dashkite/joy`.
For package overview and usage guidance, read [README](../README.md) and [Documentation Overview](index.md).

## Public Interface

The public interface exposes functional programming, generic dispatch, collection, text, timing, type-predicate, and deep-value utilities for both `node` and `browser` environments via the `"."` and `"./*"` export map entries in `package.json`.
Because `"./*"` maps `./build/{node,browser}/src/*.js` directly to external consumers, every module in `src/` forms part of the public subpath surface and the package defines no separate internal-only modules.
Callers and external callbacks or protocol objects at this boundary are untrusted.
Public entry points MUST validate preconditions and fail fast on contract violations, and functions invoking external extension protocols (such as custom `.equal` implementations or event emitters passed to `events`) treat protocol outputs as untrusted boundary inputs.

- **Root Package Entry (`@dashkite/joy` via `src/index.coffee`)**:
  - Re-exports all named exports from `function`, `generic`, `array`, `set`, `iterable`, `math`, `metaclass`, `object`, `predicate`, `text`, `time`, `type`, and `value`. Where identifier names overlap across categories (such as `map` in `function` and `iterable`, `merge` in `object` and `value`, `collapse` in `object` and `text`, and `replace` in `text` and `value`), callers import from the specific category subpath to disambiguate. `@dashkite/joy/promise` is intentionally excluded from the root barrel and accessed exclusively via subpath import.
- **Category Subpath Exports (`@dashkite/joy/*`)**:
  - `@dashkite/joy/array` (`src/array.coffee`): Named exports `first`, `second`, `third`, `fourth`, `fifth`, `nth`, `last`, `rest`, `push`, `pop`, `shift`, `unshift`, `enqueue`, `dequeue`, `peek`, `poke`, `splice`, `insert`, `remove`, `cat`, `slice`, `fill`, `range`, `pluck`, `pair`, `sort`, `compact`, and `shuffle`.
  - `@dashkite/joy/function` (`src/function.coffee`): Named exports (also exported together as the `default` object) `identity`, `wrap`, `arity`, `unary`, `binary`, `ternary`, `flip`, `curry`, `_`, `substitute`, `partial`, `spread`, `stack`, `pipe`, `compose`, `wait`, `flow`, `bpipe`, `bcompose`, `bflow`, `tee`, `rtee`, `once`, `memoize`, `apply`, `bind`, `detach`, `send`, `chain`, `map`, and `proxy`.
  - `@dashkite/joy/generic` (`src/generic.coffee`): Named exports `Generic` (`create`, `define`, `lookup`) and `generic` for creating and extending predicate-dispatched generic functions that fail fast with `TypeError` when no registered term signature matches.
  - `@dashkite/joy/iterable` (`src/iterable.coffee`): Named exports `includes`, `uniqueBy`, `map`, `project`, `find`, `tap`, `select`, `reject`, `resolve`, `zip`, `collect`, `start`, `each`, `reduce`, `join`, `partition`, `Queue` (`make`, `create`, `enqueue`, `dequeue`, `isIdle`, `[Symbol.asyncIterator]`), and `events`.
  - `@dashkite/joy/math` (`src/math.coffee`): Named exports `gt`, `lt`, `gte`, `lte`, `add`, `sub`, `mul`, `div`, `mod`, `isModulo`, `even`, `odd`, `min`, `max`, `abs`, `pow`, `square`, and `cube`.
  - `@dashkite/joy/metaclass` (`src/metaclass.coffee`): Named exports `property`, `getter`, `setter`, `method`, `properties`, `getters`, `setters`, `methods`, `mixin`, and `metaclass` (producing base classes with static descriptor helpers for instance and class properties, getters, and setters).
  - `@dashkite/joy/object` (`src/object.coffee`): Named exports `keys`, `values`, `pairs`, `get`, `set`, `has`, `mask`, `exclude`, `assign`, `merge`, `query`, `tag`, `expand`, `collapse`, `getx`, `setx`, and `hasx`.
  - `@dashkite/joy/predicate` (`src/predicate.coffee`): Named exports `negate`, `any`, `all`, `test`, `branch`, and `attempt`, supporting both synchronous and Promise-returning predicates with short-circuit evaluation.
  - `@dashkite/joy/promise` (`src/promise.coffee`, subpath export only): Named exports `promise`, `resolve`, `reject`, `all`, `any`, `race`, and `map`.
  - `@dashkite/joy/set` (`src/set.coffee`): Named exports `union`, `intersection`, `symmetricDifference`, `difference`, `unique`, and `duplicates`.
  - `@dashkite/joy/text` (`src/text.coffee`): Named exports `toString`, `toBase`, `fromBase`, `parseNumber`, `toUpperCase`, `toLowerCase`, `collapse`, `normalize`, `uncase`, `gloss`, `camelCase`, `dashed`, `dashes`, `dash`, `hyphenate`, `underscored`, `underscores`, `underscore`, `snakeCase`, `capitalize`, `titleCase`, `trim`, `truncate`, `elide`, `enclose`, `quote`, `dquote`, `squote`, `startsWith`, `endsWith`, `pad`, `padEnd`, `padStart`, `repeat`, `split`, `w`, `words`, `isBlank`, `match`, `isMatch`, `replace`, and `interpolate`.
  - `@dashkite/joy/time` (`src/time.coffee`): Named exports (also exported together as the `default` object) `sleep`, `timer`, `milliseconds`, `benchmark`, `measure`, `debounce`, `frame`, and `expect`.
  - `@dashkite/joy/type` (`src/type.coffee`): Named exports `prototype`, `isPrototype`, `isType`, `isKind`, `isSynonymousType`, `isSynonymousKind`, `isDerivedFrom`, `Type` (`create`, `define`), `instanceOf`, `isNull`, `isNotNull`, `isDefined`, `isUndefined`, `isNullish`, `isNotNullish`, `isAny`, `isBoolean`, `isString`, `isSymbol`, `isNumber`, `isNaN`, `isFinite`, `isInteger`, `isBigInt`, `isDate`, `isError`, `isRegExp`, `isPromise`, `isThenable`, `isObject`, `isArray`, `isMap`, `isWeakMap`, `isSet`, `isURL`, `isRegularFunction`, `GeneratorFunction`, `isGeneratorFunction`, `AsyncGeneratorFunction`, `isAsyncGeneratorFunction`, `ReactorFunction`, `isReactorFunction`, `isAsyncFunction`, `isFunction`, `isBuffer`, `isArrayBuffer`, `isDataView`, `isTypedArray`, `isIterable`, `isIterator`, `isReactive`, `isReagent`, `isAsyncIterable`, `isReactor`, and `isAsyncIterator`.
  - `@dashkite/joy/value` (`src/value.coffee`): Named exports `equal`, `notEqual`, `eq`, `neq`, `clone`, `size`, `isEmpty`, `merge`, and `replace`.
- **Extension Protocols**:
  - **Custom Equality Protocol (`equal` in `@dashkite/joy/value`)**: Objects implementing an `.equal(other)` method participate directly in generic deep-equality dispatch.
  - **Event Source Protocol (`events` in `@dashkite/joy/iterable`)**: Event emitters implementing `.on(name, handler)` or `.addEventListener(name, handler)` can be adapted into infinite async generators, while objects lacking both methods are rejected immediately with a `TypeError`.

## Boundary Evolution

Boundaries remain fluid during active development.
Authors MAY adjust public and internal boundaries provided they update the Contract Triad in lockstep:
1. Update Code: Add precondition validation when introducing or promoting public exports, or remove redundant defensive guards when extracting non-exported internal modules.
2. Update Tests: Add or update boundary rejection tests and postcondition assertions in the corresponding `test/<category>.coffee` module while keeping `test/index.coffee` as a top-level coordinator.
3. Update Documentation: Update `docs/interfaces.md` and the corresponding reference pages under `docs/reference/`.
