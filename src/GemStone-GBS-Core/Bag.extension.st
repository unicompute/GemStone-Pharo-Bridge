Extension { #name : 'Bag' }

{ #category : '*GemStone-GBS-Core' }
Bag >> gbxDelegate [
	^ GbsMaterializedObjectDirtyTracker delegateForObject: self
]

{ #category : '*GemStone-GBS-Core' }
Bag >> add: newObject withOccurrences: anInteger [
	| gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == Bag or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ Bag or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	gbsHooks ifTrue: [
		self gbsEnsureMutationAllowedAt: newObject noModError: nil ].
	contents at: newObject put: (contents at: newObject ifAbsent: [ 0 ]) + anInteger.
	gbsHooks ifTrue: [ self gbxConsiderModified ].
	^ newObject
]

{ #category : '*GemStone-GBS-Core' }
Bag >> remove: oldObject ifAbsent: exceptionBlock [
	| count gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == Bag or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ Bag or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	count := contents at: oldObject ifAbsent: [ ^ exceptionBlock value ].
	gbsHooks ifTrue: [
		self gbsEnsureMutationAllowedAt: oldObject noModError: nil ].
	count = 1
		ifTrue: [ contents removeKey: oldObject ]
		ifFalse: [ contents at: oldObject put: count - 1 ].
	gbsHooks ifTrue: [ self gbxConsiderModified ].
	^ oldObject
]

{ #category : '*GemStone-GBS-Core' }
Bag >> removeKey: oldObject ifAbsent: exceptionBlock [
	| gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == Bag or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ Bag or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	contents at: oldObject ifAbsent: [ ^ exceptionBlock value ].
	gbsHooks ifTrue: [
		self gbsEnsureMutationAllowedAt: oldObject noModError: nil ].
	contents removeKey: oldObject.
	gbsHooks ifTrue: [ self gbxConsiderModified ].
	^ oldObject
]
