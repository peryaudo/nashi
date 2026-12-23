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

## Domain recorded

No page gives a rule from text style, category and input to the result. The goldens do: see "Scaling". The
`value_table_*` probes record every text style at each of the twelve sized categories with inputs 17, 100 and 1000, and
`category_raw_values` the thirteen raw values. Widths are recorded only for test fonts loaded by name.

## Scaling

A value is `value * h(category) / h(large)`, rounded to the nearest third of a point, where `h` is one whole line height per
text style and category. The rows of `h` are the whole numbers that reproduce all three inputs of each `value_table_*`
golden. With a `large` entry from 10 to 59 each row has one solution (`caption2` has a second, its doubles,
which gives the same ratios). Several entries differ from [hig], for example `headline` at
`accessibilityExtraExtraLarge` (51, the page has 56), so the rows are kept apart from the preferred fonts' table.

The point size of a scaled font is that value rounded to the nearest whole number; no third lies halfway. A positive
`maximumPointSize` is then applied to the rounded size, without rounding again.

## Answers from the oracle

- U1, U2, U3: as in "Scaling" (`value_inputs_*`, `value_table_*`, `value_fractions_*`).
- U4: zero stays zero, and `-v` gives the negation of `v` (`value_zero_negative_*`).
- U5: the oracle's results are thirds of a point, with a collection that holds only the category as with the form without
  traits (`value_without_traits`). Nashi uses thirds always.
- U6: `nil`, a collection without a category, `unspecified` and an unknown category give the `large` values
  (`value_nil_traits`, `value_traits_without_category`, `value_unspecified_category`, `value_unknown_category`,
  `font_traits_without_size`). `preferredContentSizeCategory` of a collection made with an unknown category reads
  `unspecified` (`category_traits_read_back`).
- U7: each form without traits equals its form with `large` traits (`value_without_traits`, `font_without_traits`).
- U8: `default` is one object. Each `init` and each `metrics` call gives a new object, unequal to the others
  (`object_identity`).
- U9: a metrics object of an unknown text style gives 17 and 1000 back at the largest size, and the process goes on
  (`value_unknown_style`).
- U10: as in "Scaling" (`font_point_sizes_by_category`, `font_point_sizes_by_style`).
- U11: the result has the base's name and family and the metrics of the named font at its point size. It is not equal to
  that named font or to the base, also at `large` (`font_metrics_*`). The forms with and without traits give equal fonts
  (`font_without_traits`); a result capped at 200 is not equal to the uncapped one of the same size
  (`maximum_above_scaled_size`). `lineHeight` of a named font excludes its leading (`font_metrics_bold_extra_small`).
  Results of different text styles' metrics are unequal and hash differently (`equality_across_text_styles`). Results
  from base sizes 17 and 17.3 that round to one point size are unequal and hash alike (`equality_across_base_sizes`). A
  maximum of zero gives the same object as no maximum (`equality_with_zero_maximum`). One size reached from different
  categories gives one object (`equality_across_categories`). Two positive maximums that leave one size give unequal
  results with different hashes, and so do one such maximum and none (`equality_across_positive_maximums`). A negative
  maximum gives a result unequal to the uncapped one and to that of another negative maximum, with equal hashes
  (`equality_with_negative_maximum`).
- Fractional values under an unknown text style are rounded to thirds (`value_unknown_style_fractions`).
- A view's `preferredContentSizeCategory` is `large`, detached or in a key window (`category_of_detached_view`,
  `category_of_view_in_key_window`).
- U12: a system, bold system or preferred base keeps its face and takes the new size; a preferred font's leading grows in
  proportion to the size (`system_font_base`, `bold_system_font_base`, `preferred_font_base`).
- U13: the cap holds below the base size, also at `large`, and a fractional cap is the point size itself. Zero and negative
  maximums are no limit (`maximum_*`).
- U14: see "Ended the process".

## Not probed

- NaN and infinite values (Nashi: NaN stays NaN, an infinity stays itself) and NaN or infinite maximums (Nashi: NaN is as
  zero, negative infinity as a negative maximum, positive infinity as a positive one).
- A base whose scaled size rounds to zero (Nashi: the point size is zero).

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

## Further probes

- `category_of_detached_view` and `category_of_view_in_key_window` record the category that `UIView.traitCollection` holds.
  It follows the simulator's size setting, so it is recorded only under the oracle's standing setting.
- `equality_across_text_styles`, `equality_across_base_sizes` and `equality_with_zero_maximum` record `==`, equal hashes and
  identity of pairs of scaled fonts, with the faces and point sizes of each pair.
- `equality_across_categories`, `equality_across_positive_maximums` and `equality_with_negative_maximum` record the same for
  one size reached from different categories, from two positive maximums, and with negative maximums.
- `value_unknown_style_fractions` passes fractional values under an unknown text style, to show any rounding.

