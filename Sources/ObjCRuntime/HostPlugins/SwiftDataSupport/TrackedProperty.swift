// SPDX-License-Identifier: Apache-2.0

// Used by the Nashi model macro for stored properties with property observers.
@attached(accessor, names: named(init), named(get), named(set), named(_modify))
@attached(peer, names: prefixed(_))
public macro NashiTrackedStoredProperty() = #externalMacro(module: "NashiSwiftDataMacros", type: "TrackedStoredPropertyMacro")


// Completes relationship initialization once the model's stored properties exist.
@attached(body)
public macro NashiFinishModelInitialization() = #externalMacro(module: "NashiSwiftDataMacros", type: "FinishModelInitializationMacro")
