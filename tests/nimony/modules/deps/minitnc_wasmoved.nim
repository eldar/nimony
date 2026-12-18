# Startup code that is only the `=wasMoved` of a global without a value: it
# writes the RTTI of an object and the empty state of a string.
when defined(nimony):
  {.feature: "assumeSync".}
type
  Shape = object of RootObj
    sides: int
  Holder = object
    shape: Shape
var shape: Shape
var held: array[2, Holder]
var name: string
proc hooked*(): int =
  result = shape.sides + name.len
  if shape of Shape: inc result
  if held[1].shape of Shape: inc result
