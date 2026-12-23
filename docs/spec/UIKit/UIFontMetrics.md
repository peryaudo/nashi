<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIFontMetrics

Spec memo for `UIFontMetrics`, `UIFont.TextStyle.metrics` and the content size categories they are asked about. Statements
under "Documented behavior" are own-words summaries of the cited pages. The oracle has run for this area; see "Ended the process".

## Sources

Read 2026-12-22, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`, `M` for `U/uifontmetrics`, `C` for `U/uicontentsizecategory`.

| Tag | Page |
|---|---|
| [class] | M |
| [default], [init] | M/default, M/init(fortextstyle:) |
| [font], [fontTraits] | M/scaledfont(for:), M/scaledfont(for:compatiblewith:) |
| [max], [maxTraits] | M/scaledfont(for:maximumpointsize:), M/scaledfont(for:maximumpointsize:compatiblewith:) |
| [value], [valueTraits] | M/scaledvalue(for:), M/scaledvalue(for:compatiblewith:) |
| [auto] | U/scaling-fonts-automatically |
| [style] | U/uifont/textstyle/metrics |
| [cat] | C and its constant pages and C/init(rawvalue:). The data of C/large answered 404; its declaration is the one C lists |
| [traits] | U/uitraitcollection/init(preferredcontentsizecategory:), U/uitraitcollection/preferredcontentsizecategory |
| [hig] | https://developer.apple.com/design/human-interface-guidelines/typography, its size tables only |

## Scope

- `UIFontMetrics` is transcribed whole under this area.
- `UIContentSizeCategory` is not transcribed whole: its thirteen constants and raw value are filed under
  `UIKit/UIContentSizeCategory`. The two `UITraitCollection` members are filed under `UIKit/UITraitCollection`.
- `UIFont.TextStyle.metrics` keeps its entry under `UIKit/UIFontTextStyles`.

## Documented behavior

- A font metrics object scales custom fonts and layout values for Dynamic Type. It is made for one text style [class][init].
- `UIFontMetrics.default` is the metrics object of the body style [default].
- `UIFont.TextStyle.metrics` is the metrics object that corresponds to the style [style].
- `scaledFont(for:)` returns a version of the given font, scaled for the current Dynamic Type setting with the metrics' style
  information. The given font should have the size meant for the default setting, `large`, and must not have been scaled
  already: passing a scaled font raises an exception [font][auto]. The other three `scaledFont` forms state the same rule
  [fontTraits][max][maxTraits].
- The `maximumPointSize` forms also keep the result's point size from exceeding the given size [max][maxTraits].
- `scaledValue(for:)` scales a layout value, meant as the height of something that holds text at the default setting, for the
  current setting [value].
- The `compatibleWith` forms take an optional trait collection and return a result fit for an interface with those traits
  [fontTraits][maxTraits][valueTraits].
- Scaled fonts behave as preferred fonts do, and scale in a manner similar to the metrics' text style [auto].
- The class is an `NSObject` subclass and is `Sendable` [class].
- The categories, smallest first: `extraSmall`, `small`, `medium`, `large` (the default), `extraLarge`, `extraExtraLarge`,
  `extraExtraExtraLarge`, then the accessibility sizes `accessibilityMedium`, `accessibilityLarge`,
  `accessibilityExtraLarge`, `accessibilityExtraExtraLarge`, `accessibilityExtraExtraExtraLarge`. `unspecified` is a separate
  value [cat][auto].
- `UITraitCollection(preferredContentSizeCategory:)` holds only that trait; `preferredContentSizeCategory` reads it [traits].

## Domain to record

No page gives a rule from text style, category and input to the result. Unless a rule over the oracle's records is shown to
generate them, the answers are one datum per point, and the domain must be recorded whole: every text style (the eleven of
iOS 13 and earlier, `extraLargeTitle`, `extraLargeTitle2`) at each of the twelve sized categories, with inputs large enough
to expose the factor. One probe may record a whole table, which keeps the count within the item's limit of eighty.

The raw values of the thirteen category constants are also one datum each, and all are to be recorded.

Widths are recorded only for test fonts loaded by name. A probe that takes a system or preferred font records its sizes and
vertical metrics, not widths.

## Unspecified: confirm with a probe

Scaled values:

1. U1. How `scaledValue(for: v, compatibleWith:)` depends on `v` for one style and category: a factor times `v`, a fixed
   amount added to `v`, or something else. Probe several `v`, among them 1, 17, 100 and 1000, in one category.
2. U2. If it is a factor, whether it is the ratio of the style's preferred point size to that at `large`, the ratio of line
   heights, or neither. Body at `accessibilityExtraExtraExtraLarge` with `v` = 1000 tells these apart.
3. U3. The rounding of the result (none, to a whole number, a half or a third of a point; nearest, up or down). Probe
   fractional `v` such as 0.1, 1, 10.5 and 17.3, at `large` too, to see whether `large` returns `v` unchanged.
4. U4. Zero and negative `v`: zero, the negation of the positive answer, a differently rounded value, or a clamp. Probe `v`
   and `-v` with a `v` whose answer is rounded.
5. U5. Whether the rounding follows a display scale. Probe the same input with a trait collection that holds only the category,
   and as the form without a trait collection.

Traits and objects:

6. U6. What a `nil` trait collection, a collection without a content size category, and `unspecified` answer: the `large`
   values, the current setting, or something else.
7. U7. Whether the current setting of a probe process is `large`, so that each form without traits equals its form with
   `large` traits.
8. U8. Whether `default`, `UIFontMetrics(forTextStyle: .body)` and `UIFont.TextStyle.body.metrics` are one object, equal but
   distinct, or unequal, and the same question for two calls of each.
9. U9. What a metrics object of a text style with an unknown raw value answers, or whether the process ends.

Scaled fonts:

10. U10. The point size of `scaledFont(for:)`: equal to `scaledValue(for:)` of the font's point size, or rounded differently.
    Probe fractional base sizes such as 10.5 and 17.3, at `large` and at other categories.
11. U11. The result's font name, family, ascender, descender, line height, leading and descriptor text style, compared with
    the test font of the same size from `UIFont(name:size:)`. At `large`, whether the result is the given object, equal to it,
    or distinct.
12. U12. The same for a system font, a bold system font, and a `preferredFont(forTextStyle:)` font given as the base.
13. U13. With `maximumPointSize`: whether the cap holds when it is below the base size, also at `large`; what zero and a
    negative maximum mean (no limit, or a size); and whether a fractional maximum is applied before or after rounding. A cap
    above the scaled size tells whether the answer equals the uncapped one.
14. U14. Which inputs count as already scaled and end the process: the result of each of the four forms, also at `large` where
    the size did not change, a `preferredFont` font, `withSize(_:)` of a scaled font, and a font made from a scaled font's
    descriptor. Of a case where the process ends, record only that it ended, with its precondition (R66).

## Probe coverage notes

- U2: the published body style is 17 points with 22 points leading at `large`, and 53 with 62 at the largest accessibility
  size [hig]. So for 1000 at that size a factor from the point sizes gives about 3117.65 and one from the leading about
  2818.18. The probes record the value only; no probe asks `preferredFont` for another category, which stays with
  `UIKit/UIFontTextStyles`.
- U11: the descriptor's text style is not probed. Reading it needs members of `UIFontDescriptor` that no area has
  transcribed.
- U14: each candidate has its own `rescale_` probe, so that one that ends the process hides no other.
- The probes restore the one process-wide state they change, the registration of the test fonts.

## Ended the process

Oracle result 001798004775793-530552bb. The process ended with `NSInvalidArgumentException`, whose reason says that a font
returned by `UIFontMetrics` was used to make another scaled font (U14).

- Call: `scaledFont(for:compatibleWith:)` of `UIFontMetrics(forTextStyle: .body)`. Input: the result of the same call on
  `BIZUDGothic-Regular` at 17, with `large` traits.
- Call: the same method, with traits of `accessibilityExtraExtraExtraLarge`. Input: the result of
  `scaledFont(for:maximumPointSize:compatibleWith:)` on the same base with maximum 17 and the same traits.

Precondition: the given font was returned by a `scaledFont` form, whether or not its point size changed. In the same result
the process did not end when the input was `withSize(20)` of such a result, or `UIFont(descriptor:size:)` made from its
descriptor, or a `preferredFont` font. The forms without traits were not probed as sources of the input.
`scaled_once_at_large` and `scaled_once_capped_at_base_size` stop one call short of the two cases.

