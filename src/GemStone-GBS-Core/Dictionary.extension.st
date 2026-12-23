Extension { #name : 'Dictionary' }

{ #category : '*GemStone-GBS-Core' }
Dictionary >> gbxDelegate [
	^ GbsMaterializedObjectDirtyTracker delegateForObject: self
]

{ #category : '*GemStone-GBS-Core' }
Dictionary >> at: key put: anObject [
	| index assoc gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == Dictionary or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ Dictionary or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	gbsHooks ifTrue: [
		self gbsEnsureMutationAllowedAt: key noModError: nil ].
	index := self findElementOrNil: key.
	assoc := array at: index.
	assoc
		ifNil: [ self atNewIndex: index put: (Association key: key value: anObject) ]
		ifNotNil: [ assoc value: anObject ].
	gbsHooks ifTrue: [ self gbxConsiderModified ].
	^ anObject
]

{ #category : '*GemStone-GBS-Core' }
Dictionary >> removeKey: key ifAbsent: aBlock [
	| index assoc gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == Dictionary or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ Dictionary or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	index := self findElementOrNil: key.
	assoc := array at: index.
	assoc ifNil: [ ^ aBlock value ].
	gbsHooks ifTrue: [
		self gbsEnsureMutationAllowedAt: key noModError: nil ].
	array at: index put: nil.
	tally := tally - 1.
	self fixCollisionsFrom: index.
	gbsHooks ifTrue: [ self gbxConsiderModified ].
	^ assoc value
]
