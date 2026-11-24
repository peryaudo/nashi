# ProbeKit

The library every probe imports (PROMPT.md §7.1). The same source is built for the iOS simulator
(Swift 6.2) and on Linux; it uses only Foundation, and UIKit where `canImport(UIKit)` holds.

## API for probes

- `r.record(key, value)`: any value that can be made into JSON: `nil`, `Bool`, integers, `Double`,
  `Float`, `CGFloat`, `String`, `Substring`, `Character`, `CGPoint` as `[x, y]`, `CGSize` as
  `[width, height]`, `CGRect` as `[x, y, width, height]`, optionals, ordered collections and
  string-keyed dictionaries of these, and `NSNull`, `NSNumber`, `NSString`, `NSArray`,
  `NSDictionary`. Anything else (a set, a struct, a `Date`) stops the probe, as do an empty key and
  a key used twice.
- `r.snapshot(key, view, size:)` (UIKit only): gives the view the size, lays it out, records the structure.
- `r.screenshot(key, view)` (UIKit only): keeps a PNG for people to look at; never compared. The key
  becomes a file name: letters, digits, `.`, `_`, `-`.
- `r.clock`: a `VirtualClock`. `schedule(after:)`, `schedule(every:)`, `cancel`, `advance(by:)`, `now`, `date`.
  Due actions run in order of due time, then of scheduling. Time is kept in whole nanoseconds.
- `ProbeRunLoop.turn(passes)`, `ProbeRunLoop.run(until:timeout:)`, `ProbeRunLoop.run(for:)`: drive
  the current run loop in the default mode.

## API for hosts

`Recorder(probeID:publicClassNames:)`, then `resultJSON()` for the document and `screenshots` for
the PNG bodies. `publicClassNames` are the class names that have a documentation page; with the
default empty set every class is recorded as `"<private>"`.

## Result document

Pretty-printed with two spaces, keys sorted by UTF-8 bytes, a final newline. The text is produced
by ProbeKit itself, so the same values give the same bytes on both platforms.

```
{
  "probe": "<Module>/<Area>/<name>",
  "records": [ { "key": "...", "kind": "value" | "snapshot", "value": ... } ],   in recording order
  "schema": 1,
  "screenshots": [ "<key>", ... ]                                               not compared
}
```

Numbers: an integer is written without a fractional part (`2`); a floating-point number always
with one (`2.0`, `0.333333`), rounded to 6 decimal places, half away from zero. Magnitudes of 2^53
and above are written as Swift prints them (`1e+300`). JSON has no non-finite numbers; they are
the strings `"NaN"`, `"+Infinity"`, `"-Infinity"`.

## Snapshot node

| Member | Content |
|---|---|
| `class` | the class name, or `"<private>"` when it is not in `publicClassNames` |
| `frame`, `bounds` | `[x, y, width, height]` |
| `rootFrame` | the view's bounds converted to the snapshot's root view, for comparing nodes below a `<private>` node |
| `isHidden`, `alpha` | |
| `backgroundColor`, `tintColor` | `[r, g, b, a]` resolved for the view's traits, or `null` |
| `text` | `{ "string", "pointSize" }`, only for a public class with text (`UILabel`, `UITextField`, `UITextView`, `UIButton`) |
| `layer` | `position` `[x, y]`, `bounds`, `transform` (m11 ... m44, 16 numbers), `cornerRadius`, `opacity` |
| `accessibility` | `{ "label", "value", "traits", "frame" }`, only when the view is an accessibility element |
| `accessibilityElements` | the same for each element the view lists, only when it lists any |
| `children` | the subviews, in order; kept below a `<private>` node |
