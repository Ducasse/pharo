"
I am the bin of the abbreviations of entries: an entry belongs to me when it starts with the first character of the completion token and contains the other characters of the token in the same order, such as `degree` for `dgr`. I come after the begins-with and tolerance bins in a `CoBinnedResultSet`, and keep my entries in the order they are fetched, so the priority of the completion heuristics is kept. See `CoResultBin` for my life cycle.

## Examples

```
CoSubsequenceBin instanceOnMistypedDegree
```

## Design Rationale

- The first character must match, so that a few typed letters do not bring every name of the system that happens to contain them.
- Tokens shorter than `CoSubsequenceBin class>>minimumTokenSize` (3) are left to the begins-with bin: two letters in order match almost any name that starts with the same letter, and these matches would fill the menu before the begins-with matches are fetched.
- My matches only shrink when the token grows, so narrowing the fetchers loses none of them.

## Usage

The setting *Code Completion > Abbreviation matching* turns me on or off; it is off by default (`CoSubsequenceBin abbreviationMatchingEnabled:`). When I am off, I accept no entry, and `CoGlobalSelectorFetcher` goes back to its shortened prefix instead of scanning every selector with the first letter of the token.
"
Class {
	#name : 'CoSubsequenceBin',
	#superclass : 'CoResultBin',
	#classVars : [
		'AbbreviationMatchingEnabled'
	],
	#category : 'HeuristicCompletion-Model-Core',
	#package : 'HeuristicCompletion-Model',
	#tag : 'Core'
}

{ #category : 'settings' }
CoSubsequenceBin class >> abbreviationMatchingEnabled [

	^ AbbreviationMatchingEnabled ifNil: [ AbbreviationMatchingEnabled := false ]
]

{ #category : 'settings' }
CoSubsequenceBin class >> abbreviationMatchingEnabled: aBoolean [

	AbbreviationMatchingEnabled := aBoolean
]

{ #category : 'instances' }
CoSubsequenceBin class >> instanceOnMistypedDegree [

	<sampleInstance>
	^ self new
		  fillWithDemoEntries;
		  yourself
]

{ #category : 'accessing' }
CoSubsequenceBin class >> minimumTokenSize [
	"Answer the shortest token for which I accept entries.
	3 because a subsequence of 2 characters matches almost anything that starts with the same letter: for Or, 394 of the 527 globals starting with O contain an r (OCPragmaNode, OmEntryWriter...). They fill the menu before the fetcher reaches the begins-with match OrderedCollection, since the result set stops after a fixed number of accepted entries.
	With 3 characters the order of the letters filters enough, and abbreviations such as SPB for SpPresenterBuilder still work."

	^ 3
]

{ #category : 'settings' }
CoSubsequenceBin class >> settingsOn: aBuilder [
	"Add to the Code Completion settings a switch for abbreviation matching (SPB for SpPresenterBuilder)."

	<systemsettings>
	(aBuilder setting: #abbreviationMatchingEnabled)
		parentName: #'Code Completion';
		target: self;
		defaultValue: false;
		label: 'Abbreviation matching';
		description:
			'Also propose entries whose letters contain the typed token in order, starting with the same letter, such as SpPresenterBuilder for SPB or degree for dgr. Applies from 3 typed characters.'
]

{ #category : 'testing' }
CoSubsequenceBin >> accepts: anEntry for: aFilter [

	| token candidate position |
	self class abbreviationMatchingEnabled ifFalse: [ ^ false ].
	token := aFilter completionString asString.
	token size < self class minimumTokenSize ifTrue: [ ^ false ].
	candidate := anEntry contents asString.
	aFilter isCaseSensitive ifFalse: [
		token := token asLowercase.
		candidate := candidate asLowercase ].
	(candidate isNotEmpty and: [ candidate first = token first ]) ifFalse: [ ^ false ].
	position := 1.
	2 to: token size do: [ :index |
		position := candidate indexOf: (token at: index) startingAt: position + 1.
		position isZero ifTrue: [ ^ false ] ].
	^ true
]
