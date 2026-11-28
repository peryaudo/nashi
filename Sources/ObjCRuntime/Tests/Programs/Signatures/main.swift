// SPDX-License-Identifier: Apache-2.0
// Holds the declarations of the module ObjectiveC to the Swift declarations the documentation
// states (https://developer.apple.com/documentation/objectivec/objective-c-runtime and the
// pages it lists): each line names a declaration and its documented type, and compiles only
// when the two are the same type, nullability included. It prints the number of lines.

import ObjectiveC

var compared = 0

func same<T>(_ declared: T.Type, _ documented: T.Type) {
    compared += 1
}

// Functions: `func <name>(<parameters>) -> <result>` of each function's page.
same(type(of: class_addIvar), ((AnyClass?, UnsafePointer<CChar>, Int, UInt8, UnsafePointer<CChar>?) -> Bool).self)
same(type(of: class_addMethod), ((AnyClass?, Selector, IMP, UnsafePointer<CChar>?) -> Bool).self)
same(type(of: class_addProperty), ((AnyClass?, UnsafePointer<CChar>, UnsafePointer<objc_property_attribute_t>?, UInt32) -> Bool).self)
same(type(of: class_addProtocol), ((AnyClass?, Protocol) -> Bool).self)
same(type(of: class_conformsToProtocol), ((AnyClass?, Protocol?) -> Bool).self)
same(type(of: class_copyIvarList), ((AnyClass?, UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<Ivar>?).self)
same(type(of: class_copyMethodList), ((AnyClass?, UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<Method>?).self)
same(type(of: class_copyPropertyList), ((AnyClass?, UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<objc_property_t>?).self)
same(type(of: class_copyProtocolList), ((AnyClass?, UnsafeMutablePointer<UInt32>?) -> AutoreleasingUnsafeMutablePointer<Protocol>?).self)
same(type(of: class_createInstance), ((AnyClass?, Int) -> Any?).self)
same(type(of: class_getClassMethod), ((AnyClass?, Selector) -> Method?).self)
same(type(of: class_getClassVariable), ((AnyClass?, UnsafePointer<CChar>) -> Ivar?).self)
same(type(of: class_getImageName), ((AnyClass?) -> UnsafePointer<CChar>?).self)
same(type(of: class_getInstanceMethod), ((AnyClass?, Selector) -> Method?).self)
same(type(of: class_getInstanceSize), ((AnyClass?) -> Int).self)
same(type(of: class_getInstanceVariable), ((AnyClass?, UnsafePointer<CChar>) -> Ivar?).self)
same(type(of: class_getIvarLayout), ((AnyClass?) -> UnsafePointer<UInt8>?).self)
same(type(of: class_getMethodImplementation), ((AnyClass?, Selector) -> IMP?).self)
same(type(of: class_getName), ((AnyClass?) -> UnsafePointer<CChar>).self)
same(type(of: class_getProperty), ((AnyClass?, UnsafePointer<CChar>) -> objc_property_t?).self)
same(type(of: class_getSuperclass), ((AnyClass?) -> AnyClass?).self)
same(type(of: class_getVersion), ((AnyClass?) -> Int32).self)
same(type(of: class_getWeakIvarLayout), ((AnyClass?) -> UnsafePointer<UInt8>?).self)
same(type(of: class_isMetaClass), ((AnyClass?) -> Bool).self)
same(type(of: class_replaceMethod), ((AnyClass?, Selector, IMP, UnsafePointer<CChar>?) -> IMP?).self)
same(type(of: class_replaceProperty), ((AnyClass?, UnsafePointer<CChar>, UnsafePointer<objc_property_attribute_t>?, UInt32) -> Void).self)
same(type(of: class_respondsToSelector), ((AnyClass?, Selector) -> Bool).self)
same(type(of: class_setIvarLayout), ((AnyClass?, UnsafePointer<UInt8>?) -> Void).self)
same(type(of: class_setVersion), ((AnyClass?, Int32) -> Void).self)
same(type(of: class_setWeakIvarLayout), ((AnyClass?, UnsafePointer<UInt8>?) -> Void).self)
same(type(of: imp_getBlock), ((IMP) -> Any?).self)
same(type(of: imp_implementationWithBlock), ((Any) -> IMP).self)
same(type(of: imp_removeBlock), ((IMP) -> Bool).self)
same(type(of: ivar_getName), ((Ivar) -> UnsafePointer<CChar>?).self)
same(type(of: ivar_getOffset), ((Ivar) -> Int).self)
same(type(of: ivar_getTypeEncoding), ((Ivar) -> UnsafePointer<CChar>?).self)
same(type(of: method_copyArgumentType), ((Method, UInt32) -> UnsafeMutablePointer<CChar>?).self)
same(type(of: method_copyReturnType), ((Method) -> UnsafeMutablePointer<CChar>).self)
same(type(of: method_exchangeImplementations), ((Method, Method) -> Void).self)
same(type(of: method_getArgumentType), ((Method, UInt32, UnsafeMutablePointer<CChar>?, Int) -> Void).self)
same(type(of: method_getImplementation), ((Method) -> IMP).self)
same(type(of: method_getName), ((Method) -> Selector).self)
same(type(of: method_getNumberOfArguments), ((Method) -> UInt32).self)
same(type(of: method_getReturnType), ((Method, UnsafeMutablePointer<CChar>, Int) -> Void).self)
same(type(of: method_getTypeEncoding), ((Method) -> UnsafePointer<CChar>?).self)
same(type(of: method_setImplementation), ((Method, IMP) -> IMP).self)
same(type(of: objc_addLoadImageFunc), ((objc_func_loadImage) -> Void).self)
same(type(of: objc_allocateClassPair), ((AnyClass?, UnsafePointer<CChar>, Int) -> AnyClass?).self)
same(type(of: objc_allocateProtocol), ((UnsafePointer<CChar>) -> Protocol?).self)
same(type(of: objc_begin_catch), ((UnsafeMutableRawPointer) -> Any).self)
same(type(of: objc_copyClassList), ((UnsafeMutablePointer<UInt32>?) -> AutoreleasingUnsafeMutablePointer<AnyClass>?).self)
same(type(of: objc_copyClassNamesForImage), ((UnsafePointer<CChar>, UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<UnsafePointer<CChar>>?).self)
same(type(of: objc_copyImageNames), ((UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<UnsafePointer<CChar>>).self)
same(type(of: objc_copyProtocolList), ((UnsafeMutablePointer<UInt32>?) -> AutoreleasingUnsafeMutablePointer<Protocol>?).self)
same(type(of: objc_disposeClassPair), ((AnyClass) -> Void).self)
same(type(of: objc_duplicateClass), ((AnyClass, UnsafePointer<CChar>, Int) -> AnyClass).self)
same(type(of: objc_end_catch), (() -> Void).self)
same(type(of: objc_enumerationMutation), ((Any) -> Void).self)
same(type(of: objc_exception_rethrow), (() -> Never).self)
same(type(of: objc_exception_throw), ((Any) -> Never).self)
same(type(of: objc_getAssociatedObject), ((Any, UnsafeRawPointer) -> Any?).self)
same(type(of: objc_getClass), ((UnsafePointer<CChar>) -> Any?).self)
same(type(of: objc_getClassList), ((AutoreleasingUnsafeMutablePointer<AnyClass>?, Int32) -> Int32).self)
same(type(of: objc_getMetaClass), ((UnsafePointer<CChar>) -> Any?).self)
same(type(of: objc_getProtocol), ((UnsafePointer<CChar>) -> Protocol?).self)
same(type(of: objc_getRequiredClass), ((UnsafePointer<CChar>) -> AnyClass).self)
same(type(of: objc_loadWeak), ((AutoreleasingUnsafeMutablePointer<AnyObject?>) -> Any?).self)
same(type(of: objc_lookUpClass), ((UnsafePointer<CChar>) -> AnyClass?).self)
same(type(of: objc_registerClassPair), ((AnyClass) -> Void).self)
same(type(of: objc_registerProtocol), ((Protocol) -> Void).self)
same(type(of: objc_removeAssociatedObjects), ((Any) -> Void).self)
same(type(of: objc_setAssociatedObject), ((Any, UnsafeRawPointer, Any?, objc_AssociationPolicy) -> Void).self)
same(type(of: objc_setEnumerationMutationHandler), (((@convention(c) (Any) -> Void)?) -> Void).self)
same(type(of: objc_setExceptionMatcher), ((objc_exception_matcher) -> objc_exception_matcher).self)
same(type(of: objc_setExceptionPreprocessor), ((objc_exception_preprocessor) -> objc_exception_preprocessor).self)
same(type(of: objc_setForwardHandler), ((UnsafeMutableRawPointer, UnsafeMutableRawPointer) -> Void).self)
same(type(of: objc_setHook_getClass), ((objc_hook_getClass, UnsafeMutablePointer<objc_hook_getClass?>) -> Void).self)
same(type(of: objc_setHook_getImageName), ((objc_hook_getImageName, UnsafeMutablePointer<objc_hook_getImageName?>) -> Void).self)
same(type(of: objc_setHook_lazyClassNamer), ((objc_hook_lazyClassNamer, UnsafeMutablePointer<objc_hook_lazyClassNamer>) -> Void).self)
same(type(of: objc_setUncaughtExceptionHandler), ((objc_uncaught_exception_handler) -> objc_uncaught_exception_handler).self)
same(type(of: objc_storeWeak), ((AutoreleasingUnsafeMutablePointer<AnyObject?>, Any?) -> Any?).self)
same(type(of: objc_terminate), (() -> Never).self)
same(type(of: object_getClass), ((Any?) -> AnyClass?).self)
same(type(of: object_getClassName), ((Any?) -> UnsafePointer<CChar>).self)
same(type(of: object_getIndexedIvars), ((Any?) -> UnsafeMutableRawPointer?).self)
same(type(of: object_getIvar), ((Any?, Ivar) -> Any?).self)
same(type(of: object_isClass), ((Any?) -> Bool).self)
same(type(of: object_setClass), ((Any?, AnyClass) -> AnyClass?).self)
same(type(of: object_setIvar), ((Any?, Ivar, Any?) -> Void).self)
same(type(of: object_setIvarWithStrongDefault), ((Any?, Ivar, Any?) -> Void).self)
same(type(of: property_copyAttributeList), ((objc_property_t, UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<objc_property_attribute_t>?).self)
same(type(of: property_copyAttributeValue), ((objc_property_t, UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?).self)
same(type(of: property_getAttributes), ((objc_property_t) -> UnsafePointer<CChar>?).self)
same(type(of: property_getName), ((objc_property_t) -> UnsafePointer<CChar>).self)
same(type(of: protocol_addMethodDescription), ((Protocol, Selector, UnsafePointer<CChar>?, Bool, Bool) -> Void).self)
same(type(of: protocol_addProperty), ((Protocol, UnsafePointer<CChar>, UnsafePointer<objc_property_attribute_t>?, UInt32, Bool, Bool) -> Void).self)
same(type(of: protocol_addProtocol), ((Protocol, Protocol) -> Void).self)
same(type(of: protocol_conformsToProtocol), ((Protocol?, Protocol?) -> Bool).self)
same(type(of: protocol_copyMethodDescriptionList), ((Protocol, Bool, Bool, UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<objc_method_description>?).self)
same(type(of: protocol_copyPropertyList), ((Protocol, UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<objc_property_t>?).self)
same(type(of: protocol_copyPropertyList2), ((Protocol, UnsafeMutablePointer<UInt32>?, Bool, Bool) -> UnsafeMutablePointer<objc_property_t>?).self)
same(type(of: protocol_copyProtocolList), ((Protocol, UnsafeMutablePointer<UInt32>?) -> AutoreleasingUnsafeMutablePointer<Protocol>?).self)
same(type(of: protocol_getMethodDescription), ((Protocol, Selector, Bool, Bool) -> objc_method_description).self)
same(type(of: protocol_getName), ((Protocol) -> UnsafePointer<CChar>).self)
same(type(of: protocol_getProperty), ((Protocol, UnsafePointer<CChar>, Bool, Bool) -> objc_property_t?).self)
same(type(of: protocol_isEqual), ((Protocol?, Protocol?) -> Bool).self)
same(type(of: sel_getName), ((Selector) -> UnsafePointer<CChar>).self)
same(type(of: sel_getUid), ((UnsafePointer<CChar>) -> Selector).self)
same(type(of: sel_isEqual), ((Selector, Selector) -> Bool).self)
same(type(of: sel_isMapped), ((Selector) -> Bool).self)
same(type(of: sel_registerName), ((UnsafePointer<CChar>) -> Selector).self)

// Types.
same(IMP.self, OpaquePointer.self)
same(Method.self, OpaquePointer.self)
same(Ivar.self, OpaquePointer.self)
same(Category.self, OpaquePointer.self)
same(objc_property_t.self, OpaquePointer.self)
same(objc_objectptr_t.self, UnsafeRawPointer.self)
same(NSInteger.self, Int.self)
same(type(of: NSIntegerMax), Int.self)
same(objc_hook_getClass.self, (@convention(c) (UnsafePointer<CChar>, AutoreleasingUnsafeMutablePointer<AnyClass?>) -> ObjCBool).self)
same(objc_hook_getImageName.self, (@convention(c) (AnyClass, UnsafeMutablePointer<UnsafePointer<CChar>?>) -> ObjCBool).self)
same(objc_hook_lazyClassNamer.self, (@convention(c) (AnyClass) -> UnsafePointer<CChar>?).self)
same(objc_func_loadImage.self, (@convention(c) (OpaquePointer) -> Void).self)
same(objc_exception_matcher.self, (@convention(c) (AnyClass, Any) -> Int32).self)
same(objc_exception_preprocessor.self, (@convention(c) (Any) -> Any).self)
same(objc_uncaught_exception_handler.self, (@convention(c) (Any?) -> Void).self)

// Structures and their fields: a field is passed `inout`, which takes its exact type alone.
func field<T>(_ declared: inout T, _ documented: T.Type) {
    compared += 1
}

var description = objc_method_description(name: Selector?.none, types: UnsafeMutablePointer<CChar>?.none)
field(&description.name, Selector?.self)
field(&description.types, UnsafeMutablePointer<CChar>?.self)
"n".withCString { text in
    var attribute = objc_property_attribute_t(name: text, value: text)
    field(&attribute.name, UnsafePointer<CChar>.self)
    field(&attribute.value, UnsafePointer<CChar>.self)
}
// objc_super and objc_object are not used here: the compiler of the toolchain, built with
// assertions, stops when it emits the initializer of a C structure with a class field or reads
// such a field. Objective-C sends to super with objc_super in the program Runtime.

// objc_AssociationPolicy.
same(type(of: objc_AssociationPolicy(rawValue: 1 as UInt)), objc_AssociationPolicy?.self)
same(type(of: [objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN, .OBJC_ASSOCIATION_RETAIN_NONATOMIC, .OBJC_ASSOCIATION_COPY_NONATOMIC,
               .OBJC_ASSOCIATION_RETAIN, .OBJC_ASSOCIATION_COPY]), [objc_AssociationPolicy].self)
same(type(of: objc_AssociationPolicy.OBJC_ASSOCIATION_COPY.rawValue), UInt.self)
same(objc_AssociationPolicy.RawValue.self, UInt.self)
same(type(of: OBJC_SYNC_SUCCESS), Int.self)
same(type(of: OBJC_SYNC_NOT_OWNING_THREAD_ERROR), Int.self)
same(type(of: OBJC_API_VERSION), Int32.self)
same(type(of: OBJC_BOOL_IS_BOOL), Int32.self)
same(type(of: OBJC_NO_GC), Int32.self)
same(type(of: OBJC_NO_GC_API), Int32.self)
same(type(of: OBJC_OLD_DISPATCH_PROTOTYPES), Int32.self)
same(type(of: OBJC_ADDLOADIMAGEFUNC_DEFINED), Int32.self)
same(type(of: OBJC_GETCLASSHOOK_DEFINED), Int32.self)
same(type(of: OBJC_REALIZECLASSFROMSWIFT_DEFINED), Int32.self)
same(type(of: OBJC_SETHOOK_LAZYCLASSNAMER_DEFINED), Int32.self)
same(type(of: NS_ENFORCE_NSOBJECT_DESIGNATED_INITIALIZER), Int32.self)

// The Swift types of the module.
same(type(of: Selector("description" as String)), Selector.self)
same(type(of: Selector(stringLiteral: "description" as String)), Selector.self)
same(type(of: ObjCBool(true as Bool)), ObjCBool.self)
same(type(of: ObjCBool(booleanLiteral: true as Bool)), ObjCBool.self)
same(type(of: \ObjCBool.boolValue), KeyPath<ObjCBool, Bool>.self)
same(type(of: \ObjCBool.description), KeyPath<ObjCBool, String>.self)
same(type(of: \ObjCBool.customMirror), KeyPath<ObjCBool, Mirror>.self)
same(type(of: \Selector.description), KeyPath<Selector, String>.self)
same(type(of: \Selector.customMirror), KeyPath<Selector, Mirror>.self)

func conforms<T: Hashable & Sendable & ExpressibleByStringLiteral & CustomStringConvertible & CustomReflectable & BitwiseCopyable>(_: T.Type) { compared += 1 }
conforms(Selector.self)
func conformsBool<T: Sendable & ExpressibleByBooleanLiteral & CustomStringConvertible & CustomReflectable & BitwiseCopyable>(_: T.Type) { compared += 1 }
conformsBool(ObjCBool.self)
func conformsZone<T: BitwiseCopyable>(_: T.Type) { compared += 1 }
conformsZone(NSZone.self)
func conformsPolicy<T: RawRepresentable & Hashable & Sendable & BitwiseCopyable>(_: T.Type) where T.RawValue == UInt { compared += 1 }
conformsPolicy(objc_AssociationPolicy.self)

// The root class and the root protocol: the Swift declarations of
// https://developer.apple.com/documentation/objectivec/nsobject-swift.class and
// https://developer.apple.com/documentation/objectivec/nsobjectprotocol.
same(type(of: NSObject()), NSObject.self)
same(type(of: NSObject.initialize), (() -> Void).self)
same(type(of: NSObject.load), (() -> Void).self)
same(type(of: NSObject.copy), ((NSObject) -> () -> Any).self)
same(type(of: NSObject.mutableCopy), ((NSObject) -> () -> Any).self)
same(type(of: NSObject.superclass as () -> AnyClass?), (() -> AnyClass?).self)
same(type(of: NSObject.isSubclass(of:)), ((AnyClass) -> Bool).self)
same(type(of: NSObject.instancesRespond(to:)), ((Selector?) -> Bool).self)
same(type(of: NSObject.conforms(to:) as (Protocol) -> Bool), ((Protocol) -> Bool).self)
same(type(of: NSObject.method(for:)), ((NSObject) -> (Selector?) -> IMP?).self)
same(type(of: NSObject.instanceMethod(for:)), ((Selector?) -> IMP?).self)
same(type(of: NSObject.forwardingTarget(for:)), ((NSObject) -> (Selector?) -> Any?).self)
same(type(of: NSObject.resolveClassMethod), ((Selector?) -> Bool).self)
same(type(of: NSObject.resolveInstanceMethod), ((Selector?) -> Bool).self)
same(type(of: NSObject.doesNotRecognizeSelector), ((NSObject) -> (Selector?) -> Void).self)
same(type(of: NSObject.hash as () -> Int), (() -> Int).self)

func rootProtocol<T: NSObjectProtocol>(_ object: T) {
    same(type(of: object.superclass), AnyClass?.self)
    same(type(of: object.isEqual), ((Any?) -> Bool).self)
    same(type(of: object.hash), Int.self)
    same(type(of: object.`self`), (() -> T).self)
    same(type(of: object.isKind(of:)), ((AnyClass) -> Bool).self)
    same(type(of: object.isMember(of:)), ((AnyClass) -> Bool).self)
    same(type(of: object.responds(to:)), ((Selector?) -> Bool).self)
    same(type(of: object.conforms(to:)), ((Protocol) -> Bool).self)
    same(type(of: object.perform(_:) as (Selector?) -> Unmanaged<AnyObject>?), ((Selector?) -> Unmanaged<AnyObject>?).self)
    same(type(of: object.perform(_:with:) as (Selector?, Any?) -> Unmanaged<AnyObject>?), ((Selector?, Any?) -> Unmanaged<AnyObject>?).self)
    same(type(of: object.perform(_:with:with:)), ((Selector?, Any?, Any?) -> Unmanaged<AnyObject>?).self)
    same(type(of: object.isProxy), (() -> Bool).self)
}
rootProtocol(NSObject())

func conformsRoot<T: NSObjectProtocol & Hashable & CVarArg>(_: T.Type) { compared += 1 }
conformsRoot(NSObject.self)
same(type(of: Protocol.self), Protocol.Type.self)

// autoreleasepool(invoking:), with a result that cannot be copied and with a typed error.
struct Token: ~Copyable { var value = 5 }
struct Refusal: Error {}
let token = autoreleasepool { Token() }
do throws(Refusal) {
    try autoreleasepool { () throws(Refusal) -> Void in if token.value != 5 { throw Refusal() } }
    compared += 2
} catch {
    compared = -1
}

print("compared:", compared)
