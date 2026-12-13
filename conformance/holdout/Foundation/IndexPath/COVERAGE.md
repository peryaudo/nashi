# Holdout coverage (Foundation/IndexPath)

Each holdout probe observes a behavior that a public probe also observes with other inputs (R60).

- `range_set_short_other`: `range_set_around_pair`, `range_set_pair_replace_tail`,
  `range_get_pair_middle`.
- `ns_coder_keyed_other_inputs`: `ns_coder_keyed_calls`.

## Ended the process (R64)

- `ns_coder_unkeyed_other_inputs` (discarded): `NSIndexPath.encode(with:)`, receiver the four-node
  path `[4, 0, 700, 2]`, coder with `allowsKeyedCoding` false. `NSInvalidArgumentException` from
  `encodeWithCoder:`. Precondition: the coder allows keyed coding. Public bounds:
  `ns_coder_unkeyed_before_encode`, `ns_coder_keyed_calls`.
- `range_set_pair_other_inputs` (discarded): `IndexPath` range subscript set, receiver `[40, 50]`,
  range `1..<1`, new value `[41, 42, 43, 44]`. Fatal error "Range 1..<1 is out of bounds of count
  2". Precondition: not `1..<1` on a two-node path. Public bounds: `range_get_pair_middle`,
  `range_set_around_pair`.
