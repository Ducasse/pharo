"
I am a fetcher looking for globals in an environment.
"
Class {
	#name : 'CoGlobalVariableFetcher',
	#superclass : 'CoGlobalFetcher',
	#category : 'HeuristicCompletion-Model-Fetchers',
	#package : 'HeuristicCompletion-Model',
	#tag : 'Fetchers'
}

{ #category : 'enumerating' }
CoGlobalVariableFetcher >> completionClass: aClass [
	"we do not use this information but other alternatives such as the CoPackageGlobalVariable needs the completion class to start with."
	
]

{ #category : 'enumerating' }
CoGlobalVariableFetcher >> entriesDo2: aBlock [

	| compl size |
	compl := filter completionString.
	size := compl size.
	
	self systemNavigation 
		allGlobalNamesStartingWith: compl " this expression was to favor beginning of the word over the rest (self tokenToCheckFrom: compl withSize: size )" 
		do:  [ :e |
				aBlock value: ((CoGlobalEntry contents: e node: astNode)
						 fetcherName: self class name;
						 yourself) ]
		caseSensitive: false
]

{ #category : 'enumerating' }
CoGlobalVariableFetcher >> entriesDo: aBlock [
	"Enumerate the global names that contain the characters of the completion token in order, whatever lies between them and whatever their case: Sde gives the pattern S*d*e*, which matches StDebugger. The bins of the result set decide which of them are proposed."

	| pattern |
	pattern := self patternFor: filter completionString.
	self systemNavigation allGlobalNamesDo: [ :e |
		(pattern match: e) ifTrue: [
			aBlock value: ((CoGlobalEntry contents: e node: astNode)
				 fetcherName: self class name;
				 yourself) ] ]
]

{ #category : 'enumerating' }
CoGlobalVariableFetcher >> entriesDoWithToken: aBlock [

	| compl size |
	compl := filter completionString.
	size := compl size.
	
	self systemNavigation 
		allGlobalNamesStartingWith: (self tokenToCheckFrom: compl withSize: size ) 
		do:  [ :e |
				aBlock value: ((CoGlobalEntry contents: e node: astNode)
						 fetcherName: self class name;
						 yourself) ]
		caseSensitive: false
]

{ #category : 'private' }
CoGlobalVariableFetcher >> patternFor: aToken [
	"Answer the pattern for String>>match: that puts a * after each character of aToken: Sde gives S*d*e*, and the empty token gives *, which matches every name."

	^ String streamContents: [ :stream |
		  aToken do: [ :each |
			  stream
				  nextPut: each;
				  nextPut: $* ].
		  aToken ifEmpty: [ stream nextPut: $* ] ]
]
