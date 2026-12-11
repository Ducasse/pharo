Class {
	#name : 'CoBinnedResultSetToleranceTest',
	#superclass : 'CoBasicCompletionTest',
	#instVars : [
		'completion',
		'rate',
		'abbreviationMatching'
	],
	#category : 'HeuristicCompletion-Tests-Core',
	#package : 'HeuristicCompletion-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
CoBinnedResultSetToleranceTest >> setUp [

	super setUp.
	rate := CoToleranceBin rate.
	CoToleranceBin enable.
	abbreviationMatching := CoSubsequenceBin abbreviationMatchingEnabled.
	CoSubsequenceBin abbreviationMatchingEnabled: true.
	systemNavigation := CoMockSystemNavigation new
		                    globals:
			                    { 'StPresenter'. 'SpPresenter'. 'SpAbstractWidgetPresenter'. 'SpMenuPresenter'. 'SpPresenterBuilder'.
			                    'Prsen'. 'Widget'. 'OpalCompiler' };
		                    yourself.
	completion := CoBinnedResultSet fetcher: (CoGlobalVariableFetcher new
		               completionClass: self completionClass;
		               systemNavigation: systemNavigation;
		               yourself)
]

{ #category : 'running' }
CoBinnedResultSetToleranceTest >> tearDown [

	CoToleranceBin rate: rate.
	CoSubsequenceBin abbreviationMatchingEnabled: abbreviationMatching.
	super tearDown
]

{ #category : 'tests' }
CoBinnedResultSetToleranceTest >> testAbbreviationMatches [
	"Entries containing the characters of the token in order are found, as degree for dgr"

	completion filter: (CoBeginsWithFilter caseSensitive: true filterString: 'SPB').
	self assert: ((completion first: 20) collect: [ :e | e contents ] as: Array) equals: #( 'SpPresenterBuilder' )
]

{ #category : 'tests' }
CoBinnedResultSetToleranceTest >> testAbbreviationMatchesAfterNarrowing [
	"As built by CoASTResultSetBuilder, the fetcher keeps a narrow history"

	completion := CoBinnedResultSet fetcher: completion fetcher withoutRepetition withNarrowHistory.
	completion filter: (CoBeginsWithFilter caseSensitive: true filterString: 'SP').
	completion first: 20.
	completion replaceFilterWith: (CoBeginsWithFilter caseSensitive: true filterString: 'SPB').
	self assert: ((completion first: 20) collect: [ :e | e contents ] as: Array) equals: #( 'SpPresenterBuilder' )
]

{ #category : 'tests' }
CoBinnedResultSetToleranceTest >> testExactAndFuzzyMatchesOrder [
	"Exact matches appear before approximate ones"

	| candidates |
	CoToleranceBin rate: 0.3.
	completion filter: (CoBeginsWithFilter caseSensitive: true filterString: 'SpPresenter').
	candidates := (completion fetch: 20) results.
	self assert: (candidates collect: [ :e | e contents ] as: Array) equals: #( 'SpPresenter' 'SpPresenterBuilder' )
]

{ #category : 'tests' }
CoBinnedResultSetToleranceTest >> testFuzzyMatchesOrder [
	"Approximate matches are ordered from the closest"

	| candidates |
	CoToleranceBin rate: 0.8.
	completion filter: (CoBeginsWithFilter caseSensitive: true filterString: 'SpPreseny').
	candidates := (completion fetch: 20) results.
	self assert: (candidates collect: [ :e | e contents ] as: Array) equals: #( 'SpPresenter' 'SpPresenterBuilder' )
]

{ #category : 'tests' }
CoBinnedResultSetToleranceTest >> testMissingLetterRanksBeforeFurtherMatches [

	| bin filter |
	bin := CoToleranceBin new.
	filter := CoCaseSensitiveBeginsWithFilter filterString: 'dgree'.
	#( dareToCompare deregisterSemaphore degrees ) do: [ :each | bin add: (CoSelectorEntry contents: each node: nil) for: filter ].
	self assert: (bin results collect: [ :each | each contents ] as: Array) equals: #( degrees dareToCompare deregisterSemaphore )
]

{ #category : 'tests' }
CoBinnedResultSetToleranceTest >> testSubsequenceDisabledBySetting [

	CoSubsequenceBin abbreviationMatchingEnabled: false.

	self deny: (CoSubsequenceBin new
		 accepts: (CoSelectorEntry contents: 'degree' node: nil)
		 for: (CoCaseSensitiveBeginsWithFilter filterString: 'dgr'))
]

{ #category : 'tests' }
CoBinnedResultSetToleranceTest >> testSubsequenceIgnoresTwoCharacterTokens [

	self deny: (CoSubsequenceBin new
		 accepts: (CoSelectorEntry contents: 'OCPragmaNode' node: nil)
		 for: (CoCaseSensitiveBeginsWithFilter filterString: 'Or'))
]

{ #category : 'tests' }
CoBinnedResultSetToleranceTest >> testSubsequenceMatchesFromThreeCharacters [

	self assert: (CoSubsequenceBin new
		 accepts: (CoSelectorEntry contents: 'degree' node: nil)
		 for: (CoCaseSensitiveBeginsWithFilter filterString: 'dgr'))
]
