<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/CommonSymbols

What the memo `docs/spec/UIKit/CommonSymbols.md` leaves open or outside this area.

## Names not in the table

458 candidates for which the simulator gave an image did not join `SystemIconTable`: apps use them
less, or the icon listed for them says less than the name. They are the rows of
`docs/spec/UIKit/common-symbol-candidates.tsv` that answer `image` and are not in the table. Such a
name gives an image; its size and drawing trap with the name.

Confirmed names without an icon of their meaning in the set are listed in
[UIImage](UIImage.md), "System icons without one in the set". Candidate composition found no icon
for `binoculars` and `guitars` either. Looked at again with the answers, the set has no icon of the
meaning of these, which give an image and stay out of the table (`-` in the candidate list):
`balloon`, `balloon.2`, `brain`, `brain.fill`, `fish`, `fish.fill`, `hands.clap`, `magazine`, `magazine.fill`, `xmark.seal`.

## Public probes left failing

- `natural_batch_0` to `_7`: each shows about 39 names times 228 resizable images in a window, so the
  target also draws every one, and the probe runs past its 10 seconds (about 1 second of processor
  time a name, measured on a loaded machine). The values are not in question: asked by
  `UIHostingController.sizeThatFits`, which draws nothing, the target gave all 1,244 strings of the
  eight goldens (about 0.15 seconds a name). The probes need that way of measuring, or a faster
  rasterizer and layout on the target.
