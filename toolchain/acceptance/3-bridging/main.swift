// SPDX-License-Identifier: Apache-2.0
// Acceptance test 3 (PROMPT.md §9.1 M2): `String` to the `NSString` equivalent and back, and
// `Array` to the `NSArray` equivalent and back.
import Foundation

let text = "nashi 梨 🍐"
let bridgedText = text as NSString
print("NSString length in UTF-16 units:", bridgedText.length)
let textBack = bridgedText as String
print("String came back equal:", textBack == text)
print("String came back as:", textBack)

let words = ["pear", "梨", "🍐"]
let bridgedWords = words as NSArray
print("NSArray count:", bridgedWords.count)
print("NSArray object(at: 1):", bridgedWords.object(at: 1) as? String ?? "not a String")
let wordsBack = bridgedWords as? [String]
print("Array came back equal:", wordsBack == words)
print("Array came back as:", wordsBack?.joined(separator: " | ") ?? "not an array of String")
