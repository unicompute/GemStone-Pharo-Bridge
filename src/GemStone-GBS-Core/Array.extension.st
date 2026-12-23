Extension { #name : 'Array' }

{ #category : '*GemStone-GBS-Core' }
Array >> at: index put: value [
	| result gbsClass gbsHooks |
	"Skip the dirty-tracking hooks unless the tracker follows the receiver or a
	 subclass answers its own gbxDelegate: they would do nothing, and they cost
	 several method lookups on every collection write. Kernel sends only, so this
	 also runs while the bridge is loading."
	gbsClass := self class.
	[ gbsClass == Array or: [ gbsClass isNil or: [ gbsClass includesSelector: #gbxDelegate ] ] ]
		whileFalse: [ gbsClass := gbsClass superclass ].
	gbsHooks := gbsClass ~~ Array or: [
		((Smalltalk globals at: #GbsMaterializedObjectSessionRegistry ifAbsent: [ nil ])
			ifNil: [ nil ]
			ifNotNil: [ :gbsRegistry | gbsRegistry at: self ifAbsent: [ nil ] ]) notNil ].
	gbsHooks ifTrue: [
		self gbsEnsureMutationAllowedAt: index noModError: nil ].
	result := self basicAt: index put: value.
	gbsHooks ifTrue: [ self gbxConsiderModified ].
	^ result
]

{ #category : '*GemStone-GBS-Core' }
Array >> gbxDelegate [
	^ GbsMaterializedObjectDirtyTracker delegateForObject: self
]
