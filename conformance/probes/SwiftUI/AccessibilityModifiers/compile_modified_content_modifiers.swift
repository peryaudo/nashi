// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_compile_modified_content_modifiers(_ r: Recorder) {
    let start: ModifiedContent<Text, AccessibilityAttachmentModifier> = Text("base").accessibilityLabel("first")
    let plain: String = "plain"
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityIdentifier(plain)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityLabel("key")
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityLabel(Text("text"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityLabel(plain)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityLabel(LocalizedStringResource("resource"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityValue("key")
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityValue(Text("text"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityValue(plain)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityValue(LocalizedStringResource("resource"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityHint("key")
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityHint(Text("text"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityHint(plain)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityHint(LocalizedStringResource("resource"))
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityAddTraits(.isLink)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityRemoveTraits(.isLink)
    let _: ModifiedContent<Text, AccessibilityAttachmentModifier> = start.accessibilityHidden(false)
    r.record("compiles", true)
}
