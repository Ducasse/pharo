"
I am the bin of the approximate matches of the completion token, for typos such as `drgee` for `degree`. I compare the token with the start of each entry, cut to the token size, using the Damerau-Levenshtein distance (substitution, insertion, deletion and transposition), and accept up to `rate × token size` edits. I keep my entries sorted from the closest to the farthest, then alphabetically. See `CoResultBin` for my life cycle.

## Examples

```
CoToleranceBin instanceOnMistypedDegree
```

## Design Rationale

- Only the start of the entry counts: the untyped rest of a name is irrelevant to what was typed so far.
- I reject entries with a different number of colons than the token, so that keyword selectors keep their arity.
- I accept nothing for tokens shorter than `minimumTokenSize` (2 by default): one or two characters would match almost everything.

## Usage

My settings are global, on the class side: `rate:` (0.4 by default), `minimumTokenSize:`, `enable`, `disable` and `reset`. They apply to every completion at once.

## Implementation Notes

- The distance computation stops as soon as a row exceeds the allowed number of edits.
- I sort my entries again at each addition; bins hold few entries (the menu shows 20), so this stays cheap.
"
Class {
	#name : 'CoToleranceBin',
	#superclass : 'CoResultBin',
	#classVars : [
		'MinimumTokenSize',
		'Rate'
	],
	#category : 'HeuristicCompletion-Model-Core',
	#package : 'HeuristicCompletion-Model',
	#tag : 'Core'
}

{ #category : 'algorithms' }
CoToleranceBin class >> damerauLevenshteinPrefixDistanceOf: token in: candidate maxDistance: maxDistance [
	"Answer the smallest optimal string alignment distance between token and a prefix of candidate, whatever its length, or nil when it exceeds maxDistance. A missing or extra letter in the token then costs one edit, instead of shifting all the letters after it."

	| previousRow currentRow twoRowsBack minInRow cost value |
	previousRow := (0 to: candidate size) asArray.
	twoRowsBack := previousRow.
	1 to: token size do: [ :i |
		currentRow := Array new: candidate size + 1.
		currentRow at: 1 put: i.
		minInRow := i.
		1 to: candidate size do: [ :j |
			cost := (token at: i) = (candidate at: j)
				        ifTrue: [ 0 ]
				        ifFalse: [ 1 ].
			value := ((currentRow at: j) + 1 min: (previousRow at: j + 1) + 1) min: (previousRow at: j) + cost.
			(i > 1 and: [ j > 1 and: [ (token at: i) = (candidate at: j - 1) and: [ (token at: i - 1) = (candidate at: j) ] ] ]) ifTrue: [
				value := value min: (twoRowsBack at: j - 1) + 1 ].
			currentRow at: j + 1 put: value.
			minInRow := minInRow min: value ].
		minInRow > maxDistance ifTrue: [ ^ nil ].
		twoRowsBack := previousRow.
		previousRow := currentRow ].
	value := previousRow min.
	^ value > maxDistance
		  ifTrue: [ nil ]
		  ifFalse: [ value ]
]

{ #category : 'default values' }
CoToleranceBin class >> defaultMinimumTokenSize [

	^ 2
]

{ #category : 'default values' }
CoToleranceBin class >> defaultRate [

	^ 0.4
]

{ #category : 'configuration' }
CoToleranceBin class >> disable [

	Rate := 0
]

{ #category : 'configuration' }
CoToleranceBin class >> enable [

	Rate := self defaultRate
]

{ #category : 'configuration' }
CoToleranceBin class >> enabled [

	^ Rate > 0
]

{ #category : 'class initialization' }
CoToleranceBin class >> initialize [

	self reset
]

{ #category : 'instances' }
CoToleranceBin class >> instanceOnMistypedDegree [

	<sampleInstance>
	^ self new
		  fillWithDemoEntries;
		  yourself
]

{ #category : 'configuration' }
CoToleranceBin class >> minimumTokenSize [

	^ MinimumTokenSize
]

{ #category : 'configuration' }
CoToleranceBin class >> minimumTokenSize: anInteger [

	MinimumTokenSize := (anInteger ifNil: [ self defaultMinimumTokenSize ]) max: 1
]

{ #category : 'configuration' }
CoToleranceBin class >> rate [

	^ Rate
]

{ #category : 'configuration' }
CoToleranceBin class >> rate: aNumber [

	Rate := ((aNumber ifNil: [ self defaultRate ]) max: 0) min: 1
]

{ #category : 'class initialization' }
CoToleranceBin class >> reset [

	Rate := self defaultRate.
	MinimumTokenSize := self defaultMinimumTokenSize
]

{ #category : 'algorithms' }
CoToleranceBin class >> scoreForCandidate: aCandidateString token: aTokenString caseSensitive: aBoolean [
	"Answer how far the start of aCandidateString is from aTokenString, between 0 (excluded) and 1, or nil when the candidate is not an approximate match: it begins with the token, it is too far, or the tolerance does not apply."

	| candidate token maxEdits distance |
	candidate := aCandidateString asString.
	token := aTokenString asString.
	aBoolean ifFalse: [
		candidate := candidate asLowercase.
		token := token asLowercase ].
	(self shouldTryFuzzyFor: token candidate: candidate) ifFalse: [ ^ nil ].
	(candidate beginsWith: token) ifTrue: [ ^ nil ].
	maxEdits := (Rate * token size) floor.
	maxEdits <= 0 ifTrue: [ ^ nil ].
	"Only the start of the candidate counts: its untyped suffix is irrelevant. A prefix longer than token size + maxEdits cannot be closer."
	distance := self
		            damerauLevenshteinPrefixDistanceOf: token
		            in: (candidate first: (token size + maxEdits min: candidate size))
		            maxDistance: maxEdits.
	(distance isNil or: [ distance isZero ]) ifTrue: [ ^ nil ].
	^ distance / token size
]

{ #category : 'algorithms' }
CoToleranceBin class >> shouldTryFuzzyFor: token candidate: candidate [

	self enabled ifFalse: [ ^ false ].
	(token size < self minimumTokenSize or: [ candidate isEmpty ]) ifTrue: [ ^ false ].
	"Keep keyword arity stable"
	^ (token occurrencesOf: $:) = (candidate occurrencesOf: $:)
]

{ #category : 'testing' }
CoToleranceBin >> accepts: anEntry for: aFilter [

	^ (self scoreOf: anEntry for: aFilter) isNotNil
]

{ #category : 'adding' }
CoToleranceBin >> add: anEntry for: aFilter [
	"Keep the approximate matches ordered from the closest to the farthest, then alphabetically."

	super add: anEntry for: aFilter.
	results sort: [ :a :b |
		| scoreA scoreB |
		scoreA := self scoreOf: a for: aFilter.
		scoreB := self scoreOf: b for: aFilter.
		scoreA = scoreB
			ifTrue: [ a contents <= b contents ]
			ifFalse: [ scoreA < scoreB ] ]
]

{ #category : 'private' }
CoToleranceBin >> scoreOf: anEntry for: aFilter [

	^ self class scoreForCandidate: anEntry contents token: aFilter completionString caseSensitive: aFilter isCaseSensitive
]
