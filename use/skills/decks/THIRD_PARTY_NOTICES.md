# Third-party notices

`@skaile/decks` bundles the third-party components below. Each is licensed under
its own terms, reproduced here. In this skill folder the npm dependencies (`yaml`,
`puppeteer-core`, …) are inlined into `bin/decks.js`; their licenses are in
`bin/NOTICES-npm.md`.

## Fonts (SIL Open Font License 1.1)

Subsetted and instanced WOFF2 files, built from the upstream sources below by
the font build script in the source repository (the script is not packed):
`tokotype/PlusJakartaSans` at commit `18d1cd2` (Plus Jakarta Sans) and the
`google/fonts` `ofl/` tree at commit `205859f` (Inter, JetBrains Mono).
The copyright lines below are quoted from the `OFL.txt` at those commits; none
of these families declares a Reserved Font Name.

| Family | Files | Copyright |
|---|---|---|
| Plus Jakarta Sans | `bin/builtin-themes/neutral/fonts/PlusJakartaSans-400.woff2`, `bin/builtin-themes/neutral/fonts/PlusJakartaSans-700.woff2`, `bin/builtin-themes/skaile/fonts/PlusJakartaSans-400.woff2`, `bin/builtin-themes/skaile/fonts/PlusJakartaSans-700.woff2`, `bin/builtin-themes/skaile-dark/fonts/PlusJakartaSans-700.woff2` | Copyright 2020 The Plus Jakarta Sans Project Authors (https://github.com/tokotype/PlusJakartaSans) |
| Inter | `bin/builtin-themes/skaile-dark/fonts/Inter-400.woff2`, `bin/builtin-themes/skaile-dark/fonts/Inter-700.woff2`, `bin/builtin-themes/consulting-report/fonts/Inter-400.woff2`, `bin/builtin-themes/consulting-report/fonts/Inter-700.woff2` | Copyright 2020 The Inter Project Authors (https://github.com/rsms/inter) |
| JetBrains Mono | `bin/builtin-themes/skaile-dark/fonts/JetBrainsMono-700.woff2`, `bin/builtin-themes/consulting-report/fonts/JetBrainsMono-700.woff2` | Copyright 2020 The JetBrains Mono Project Authors (https://github.com/JetBrains/JetBrainsMono) |

```
This Font Software is licensed under the SIL Open Font License, Version 1.1.
This license is copied below, and is also available with a FAQ at:
https://scripts.sil.org/OFL


-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded, 
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
```

## Lucide icons (ISC)

Icons from the `lucide-static` 1.66.0 npm package (https://lucide.dev),
compiled into the `core@1` library's icon module,
`dist/model/libraries/core/icons.js` in the npm package, which this skill
folder inlines into `bin/decks.js`. It is generated from the unmodified
SVGs, which stay in the source repository and are not packed:
each SVG's licence comment and its `class`, `width` and `height` attributes
are stripped, the markup is sanitized, and `class="d-icon" aria-hidden="true"`
is added. The npm package's file keeps the licence line once, at its top;
minifying drops it from `bin/decks.js`, so this notice carries it.

```
ISC License

Copyright (c) 2026 Lucide Icons and Contributors

Permission to use, copy, modify, and/or distribute this software for any
purpose with or without fee is hereby granted, provided that the above
copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
```

Of the bundled icons, `arrow-right`, `calendar`, `clock`, `compass`, `database`, `info`, `key`, `link`, `lock`, `percent`, `search`, `target` are among those Lucide's
licence lists as derived from the Feather project, which it carries under the
MIT License:

```
The MIT License (MIT) (for the icons listed above)

Copyright (c) 2013-present Cole Bemis

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Skailify client (Apache License 2.0), with the app SDK and zod

`bin/ui/skailify/skailify-core.js` is `dist/skailify.iife.js`
from the `@skaile/skailify-core` 0.1.0 npm package, copied unmodified apart
from its trailing source-map comment (no map ships; the upstream file's
sha256 is in the source repository's `skailify-core.lock.json`, left out here). The canvas serves it only
under `decks canvas --skailify <app-id>`. It bundles the client, the app SDK of
`@skaile/workspaces` and `zod`.

`@skaile/skailify-core` and `@skaile/workspaces`: Copyright (c) Skaile,
licensed under the Apache License, Version 2.0. The full licence text is in
`bin/ui/skailify/skailify-core.LICENSE.txt`, and at
http://www.apache.org/licenses/LICENSE-2.0.

`zod`:

```
MIT License

Copyright (c) 2025 Colin McDonnell

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
