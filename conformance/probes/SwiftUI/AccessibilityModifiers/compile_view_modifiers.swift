// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_compile_view_modifiers(_ r: Recorder) {
    let base = Text("base")
    let plain: String = "plain"
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityIdentifier(plain)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityLabel("key")
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityLabel(Text("text"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityLabel(plain)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityLabel(plain[...])
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityLabel(LocalizedStringResource("resource"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityValue("key")
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityValue(Text("text"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityValue(plain)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityValue(LocalizedStringResource("resource"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityHint("key")
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityHint(Text("text"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityHint(plain)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityHint(LocalizedStringResource("resource"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityAddTraits(.isButton)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityRemoveTraits([.isButton, .isHeader])
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = base.accessibilityHidden(true)
    r.record("compiles", true)
}
