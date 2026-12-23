Extension { #name : 'Set' }

{ #category : '*GemStone-GBS-Core' }
Set >> gbxDelegate [
	^ GbsMaterializedObjectDirtyTracker delegateForObject: self
]

{ #category : '*GemStone-GBS-Core' }
Set >> add: newObject [
	| index gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == Set or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ Set or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	index := self scanFor: newObject.
	(array at: index)
		ifNil: [
			gbsHooks ifTrue: [
				self gbsEnsureMutationAllowedAt: newObject noModError: nil ].
			self atNewIndex: index put: newObject asCollectionElement.
			self gbxConsiderModified ].
	^ newObject
]

{ #category : '*GemStone-GBS-Core' }
Set >> remove: oldObject ifAbsent: aBlock [
	| index gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == Set or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ Set or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	index := self findElementOrNil: oldObject.
	(array at: index) ifNil: [ ^ aBlock value ].
	gbsHooks ifTrue: [
		self gbsEnsureMutationAllowedAt: oldObject noModError: nil ].
	array at: index put: nil.
	tally := tally - 1.
	self fixCollisionsFrom: index.
	gbsHooks ifTrue: [ self gbxConsiderModified ].
	^ oldObject
]
