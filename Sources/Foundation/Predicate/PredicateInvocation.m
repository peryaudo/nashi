// SPDX-License-Identifier: Apache-2.0

#import <objc/runtime.h>
#include <ffi.h>
#include <stdlib.h>
#import "../Root/NashiUnimplemented.h"

// The Swift caller has checked that every explicit argument and the return are objects.
id _NashiInvokePredicateMethod(Method method, id receiver, SEL selector, void *const *arguments) {
    unsigned int count = method_getNumberOfArguments(method);
    ffi_type **types = calloc(count, sizeof(*types));
    void **values = calloc(count, sizeof(*values));
    if (!types || !values) {
        NASHI_UNIMPLEMENTED("NSExpression.expressionValue(with:context:)");
    }
    values[0] = &receiver;
    values[1] = &selector;
    for (unsigned int index = 2; index < count; ++index) {
        values[index] = (void *)&arguments[index - 2];
    }
    for (unsigned int index = 0; index < count; ++index) {
        types[index] = &ffi_type_pointer;
    }
    ffi_cif call;
    if (ffi_prep_cif(&call, FFI_DEFAULT_ABI, count, &ffi_type_pointer, types) != FFI_OK) {
        NASHI_UNIMPLEMENTED("NSExpression.expressionValue(with:context:)");
    }
    id result = nil;
    ffi_call(&call, FFI_FN(method_getImplementation(method)), &result, values);
    free(values);
    free(types);
    return result;
}
