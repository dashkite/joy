import { curry, wrap } from "./function"
import { any } from "./predicate"

prototype = ( value ) -> if value? then Object.getPrototypeOf value

isPrototype = curry ( p, value ) -> p? && p == prototype value

isType = curry ( type, value ) -> isPrototype type?.prototype, value

isSynonymousType = curry ( type, value ) ->
  type?.name == value.constructor.name

isKind = curry ( type, value ) ->
  ( isType type, value ) || do ->
    try
      value instanceof type
    catch
      false

isSynonymousKind = curry ( type, value ) ->
  value? && (( isSynonymousType type, value ) ||
    ( isSynonymousKind type, ( prototype value )))

isDerivedFrom = curry ( K, T ) -> isKind K, T::

isAny = wrap true

isNumber = any [
  isType Number
  isType BigInt
]

isNaN = Number.isNaN

isFinite = Number.isFinite

isInteger = Number.isInteger

isBigInt = isType BigInt

isBoolean = isType Boolean

isSymbol = isType Symbol

isDate = isType Date

isRegExp = isType RegExp

isString = isType String

isRegularFunction = isType Function

isObject = isType Object

isArray = Array.isArray

isMap = isType Map

isWeakMap = isType WeakMap

isSet = isType Set

isError = isKind Error

isURL = isType URL

isNotNullish = ( x ) -> x?

isNullish = ( x ) -> !x?

isNull = ( x ) -> x == null

isNotNull = ( x ) -> x != null

isDefined = ( x ) -> x != undefined

isUndefined = ( x ) -> x == undefined

#--------------------------------------------------------------

GeneratorFunction = ( -> yield null ).constructor

isGeneratorFunction = isType GeneratorFunction

AsyncGeneratorFunction = ( -> yield await null ).constructor

isAsyncGeneratorFunction = isType AsyncGeneratorFunction

ReactorFunction = AsyncGeneratorFunction

isReactorFunction = isAsyncGeneratorFunction

isPromise = isKind Promise

isThenable = ( x ) -> x?.then?

isAsyncFunction = isType ( -> await null ).constructor

isFunction = isKind Function

instanceOf = curry ( t, x ) -> x instanceof t

Type =
  create: ( type ) -> new type
  define: ( parent = Object ) -> class extends parent

if Buffer?
  isBuffer = isType Buffer
else
  isBuffer = ( x ) -> false

isArrayBuffer = isType ArrayBuffer
isDataView = isType DataView
isTypedArray = isKind prototype Uint8Array

isIterator = ( value ) -> value?.next? && isIterable value

isIterable = ( value ) ->
  ( value? ) && isFunction value[ Symbol.iterator ]

isReactive = ( value ) ->
  ( value? ) && isFunction value[ Symbol.asyncIterator ]

isReagent = isReactive
isAsyncIterable = isReactive
isReactor = isReactive
isAsyncIterator = isReactive

export {
  prototype
  isPrototype
  isType
  isKind
  isSynonymousType
  isSynonymousKind
  isDerivedFrom
  Type
  instanceOf
  isNull
  isNotNull
  isDefined
  isUndefined
  isNullish
  isNotNullish
  isAny
  isBoolean
  isString
  isSymbol
  isNumber
  isNaN
  isFinite
  isInteger
  isBigInt
  isDate
  isError
  isRegExp
  isPromise
  isThenable
  isObject
  isArray
  isMap
  isWeakMap
  isSet
  isURL
  isRegularFunction
  GeneratorFunction
  isGeneratorFunction
  AsyncGeneratorFunction
  isAsyncGeneratorFunction
  ReactorFunction
  isReactorFunction
  isAsyncFunction
  isFunction
  isBuffer
  isArrayBuffer
  isDataView
  isTypedArray
  isIterable
  isIterator
  isReactive
  isReagent
  isAsyncIterable
  isReactor
  isAsyncIterator
}
