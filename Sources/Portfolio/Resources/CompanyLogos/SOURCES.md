# Company logos

Thumbnails of the marks that identify each company in the portfolio list. They are
included only to identify the security. The marks remain the property of their
respective owners, and their presence here does not imply any sponsorship,
affiliation or endorsement.

## Format

Every file is a `128 x 128` opaque canvas, drawn at the size of the row icon and
clipped to a circle. The proportions live in the file, not in the SwiftUI layout, so
all the logos weigh the same in the list:

- The block is white when the mark is dark, and the brand colour with the contrast
  colour of the brand when that reads better (`ASML` white on `#233485`, `NVDA` black
  on `#76B900`).
- A mark up to `1.5:1` is scaled so its longest side is `88` px, which keeps its
  corners inside the inscribed circle.
- A wider mark, such as a wordmark, is scaled so its width is `112` px.

To add a company, compose its block with that rule, drop the PNG here named after its
ticker, and add the row below. A ticker that lists in several markets needs its venue
in the file name, as in `AMS-ASML.png`, matching the ticker format the app already
accepts.

## Sources

Composed on 2026-01-02 from the 500 px thumbnails that the Wikimedia Commons API
serves (`prop=imageinfo`, `iiurlwidth=480`). The marks were trimmed of empty margins,
scaled and centred on their block; no redrawing or distortion. Copyright status is
public domain (simple shapes and lettering), which grants no trademark right over the
mark itself.

| File | Commons file | Licence | Block |
| --- | --- | --- | --- |
| `AAPL.png` | [Apple logo black.svg](https://commons.wikimedia.org/wiki/File:Apple_logo_black.svg) | Public domain | White |
| `ASML.png` | [ASML Logo.svg](https://commons.wikimedia.org/wiki/File:ASML_Logo.svg) | Public domain | `#233485`, reversed mark |
| `MSFT.png` | [Microsoft logo.svg](https://commons.wikimedia.org/wiki/File:Microsoft_logo.svg) | Public domain | White |
| `NVDA.png` | [Nvidia logo.svg](https://commons.wikimedia.org/wiki/File:Nvidia_logo.svg) | Public domain | `#76B900` |
