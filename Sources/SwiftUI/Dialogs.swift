// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/Dialogs.md.

import Foundation
internal import NashiRuntime

public extension View {
    nonisolated func alert<A>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A) -> some View where A : View {
        nashiUnimplemented("View.alert(_:isPresented:actions:)")
    }
    nonisolated func alert<A>(_ title: Text, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A) -> some View where A : View {
        nashiUnimplemented("View.alert(_:isPresented:actions:)")
    }
    @_disfavoredOverload nonisolated func alert<S, A>(_ title: S, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A) -> some View where S : StringProtocol, A : View {
        nashiUnimplemented("View.alert(_:isPresented:actions:)")
    }
    @_disfavoredOverload nonisolated func alert<A>(_ titleResource: LocalizedStringResource, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A) -> some View where A : View {
        nashiUnimplemented("View.alert(_:isPresented:actions:)")
    }
    nonisolated func alert<A, M>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.alert(_:isPresented:actions:message:)")
    }
    nonisolated func alert<A, M>(_ title: Text, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.alert(_:isPresented:actions:message:)")
    }
    @_disfavoredOverload nonisolated func alert<S, A, M>(_ title: S, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View where S : StringProtocol, A : View, M : View {
        nashiUnimplemented("View.alert(_:isPresented:actions:message:)")
    }
    @_disfavoredOverload nonisolated func alert<A, M>(_ titleResource: LocalizedStringResource, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.alert(_:isPresented:actions:message:)")
    }
    nonisolated func alert<A, T>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View where A : View {
        nashiUnimplemented("View.alert(_:isPresented:presenting:actions:)")
    }
    nonisolated func alert<A, T>(_ title: Text, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View where A : View {
        nashiUnimplemented("View.alert(_:isPresented:presenting:actions:)")
    }
    @_disfavoredOverload nonisolated func alert<S, A, T>(_ title: S, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View where S : StringProtocol, A : View {
        nashiUnimplemented("View.alert(_:isPresented:presenting:actions:)")
    }
    @_disfavoredOverload nonisolated func alert<A, T>(_ titleResource: LocalizedStringResource, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View where A : View {
        nashiUnimplemented("View.alert(_:isPresented:presenting:actions:)")
    }
    nonisolated func alert<A, M, T>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.alert(_:isPresented:presenting:actions:message:)")
    }
    nonisolated func alert<A, M, T>(_ title: Text, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.alert(_:isPresented:presenting:actions:message:)")
    }
    @_disfavoredOverload nonisolated func alert<S, A, M, T>(_ title: S, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View where S : StringProtocol, A : View, M : View {
        nashiUnimplemented("View.alert(_:isPresented:presenting:actions:message:)")
    }
    @_disfavoredOverload nonisolated func alert<A, M, T>(_ titleResource: LocalizedStringResource, isPresented: Binding<Bool>, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.alert(_:isPresented:presenting:actions:message:)")
    }
    nonisolated func alert<E, A>(isPresented: Binding<Bool>, error: E?, @ViewBuilder actions: () -> A) -> some View where E : LocalizedError, A : View {
        nashiUnimplemented("View.alert(isPresented:error:actions:)")
    }
    nonisolated func alert<E, A, M>(isPresented: Binding<Bool>, error: E?, @ViewBuilder actions: (E) -> A, @ViewBuilder message: (E) -> M) -> some View where E : LocalizedError, A : View, M : View {
        nashiUnimplemented("View.alert(isPresented:error:actions:message:)")
    }
    nonisolated func confirmationDialog<A>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A) -> some View where A : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:actions:)")
    }
    nonisolated func confirmationDialog<A>(_ title: Text, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A) -> some View where A : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:actions:)")
    }
    @_disfavoredOverload nonisolated func confirmationDialog<S, A>(_ title: S, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A) -> some View where S : StringProtocol, A : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:actions:)")
    }
    @_disfavoredOverload nonisolated func confirmationDialog<A>(_ titleResource: LocalizedStringResource, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A) -> some View where A : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:actions:)")
    }
    nonisolated func confirmationDialog<A, M>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:actions:message:)")
    }
    nonisolated func confirmationDialog<A, M>(_ title: Text, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:actions:message:)")
    }
    @_disfavoredOverload nonisolated func confirmationDialog<S, A, M>(_ title: S, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View where S : StringProtocol, A : View, M : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:actions:message:)")
    }
    @_disfavoredOverload nonisolated func confirmationDialog<A, M>(_ titleResource: LocalizedStringResource, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:actions:message:)")
    }
    nonisolated func confirmationDialog<A, T>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View where A : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:presenting:actions:)")
    }
    nonisolated func confirmationDialog<A, T>(_ title: Text, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View where A : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:presenting:actions:)")
    }
    @_disfavoredOverload nonisolated func confirmationDialog<S, A, T>(_ title: S, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View where S : StringProtocol, A : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:presenting:actions:)")
    }
    @_disfavoredOverload nonisolated func confirmationDialog<A, T>(_ titleResource: LocalizedStringResource, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A) -> some View where A : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:presenting:actions:)")
    }
    nonisolated func confirmationDialog<A, M, T>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:presenting:actions:message:)")
    }
    nonisolated func confirmationDialog<A, M, T>(_ title: Text, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:presenting:actions:message:)")
    }
    @_disfavoredOverload nonisolated func confirmationDialog<S, A, M, T>(_ title: S, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View where S : StringProtocol, A : View, M : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:presenting:actions:message:)")
    }
    @_disfavoredOverload nonisolated func confirmationDialog<A, M, T>(_ titleResource: LocalizedStringResource, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View where A : View, M : View {
        nashiUnimplemented("View.confirmationDialog(_:isPresented:titleVisibility:presenting:actions:message:)")
    }
}
