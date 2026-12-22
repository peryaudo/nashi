// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

@available(iOS 26.0, *)
struct NCMTopLevelNote: NotificationCenter.MainActorMessage { typealias Subject = NSObject }
@available(iOS 26.0, *)
struct NCMTopLevelLaterNote: NotificationCenter.AsyncMessage { typealias Subject = NSObject }
enum NCMOuterHolder {
    @available(iOS 26.0, *)
    struct NestedNote: NotificationCenter.MainActorMessage { typealias Subject = NSObject }
    @available(iOS 26.0, *)
    struct NestedLaterNote: NotificationCenter.AsyncMessage { typealias Subject = NSObject }
}
@available(iOS 26.0, *)
struct NCMGenericNote<Element: SendableMetatype>: NotificationCenter.MainActorMessage { typealias Subject = NSObject }
@available(iOS 26.0, *)
struct NCMGenericLaterNote<Element: Sendable>: NotificationCenter.AsyncMessage { typealias Subject = NSObject }

@MainActor
func probe_Foundation_NotificationCenterMessages_u2_default_name_reflects_type(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func describe<T: NotificationCenter.MainActorMessage>(_ key: String, _ type: T.Type) {
            r.record(key + "Reflecting", T.name.rawValue == String(reflecting: type))
            r.record(key + "Describing", T.name.rawValue == String(describing: type))
            r.record(key + "EndsWithShortName", T.name.rawValue.hasSuffix(String(describing: type)))
        }
        func describeAsync<T: NotificationCenter.AsyncMessage>(_ key: String, _ type: T.Type) {
            r.record(key + "Reflecting", T.name.rawValue == String(reflecting: type))
            r.record(key + "Describing", T.name.rawValue == String(describing: type))
            r.record(key + "EndsWithShortName", T.name.rawValue.hasSuffix(String(describing: type)))
        }
        describe("topLevel", NCMTopLevelNote.self)
        describe("nested", NCMOuterHolder.NestedNote.self)
        describe("generic", NCMGenericNote<Int>.self)
        describeAsync("asyncTopLevel", NCMTopLevelLaterNote.self)
        describeAsync("asyncNested", NCMOuterHolder.NestedLaterNote.self)
        describeAsync("asyncGeneric", NCMGenericLaterNote<String>.self)
    }
}
