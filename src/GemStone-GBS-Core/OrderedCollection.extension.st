Extension { #name : 'OrderedCollection' }

{ #category : '*GemStone-GBS-Core' }
OrderedCollection >> gbxDelegate [
	^ GbsMaterializedObjectDirtyTracker delegateForObject: self
]

{ #category : '*GemStone-GBS-Core' }
OrderedCollection >> add: newObject [
	| gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == OrderedCollection or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ OrderedCollection or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	gbsHooks ifTrue: [
		self gbsEnsureMutationAllowedAt: newObject noModError: nil ].
	self addLast: newObject.
	gbsHooks ifTrue: [ self gbxConsiderModified ].
	^ newObject
]

{ #category : '*GemStone-GBS-Core' }
OrderedCollection >> remove: oldObject ifAbsent: absentBlock [
	| index gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == OrderedCollection or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ OrderedCollection or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	index := firstIndex.
	[ index <= lastIndex ]
		whileTrue: [
			oldObject = (array at: index)
				ifTrue: [
					gbsHooks ifTrue: [
						self gbsEnsureMutationAllowedAt: oldObject noModError: nil ].
					self removeIndex: index.
					gbsHooks ifTrue: [ self gbxConsiderModified ].
					^ oldObject ]
				ifFalse: [ index := index + 1 ] ].
	^ absentBlock value
]
