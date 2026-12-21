# artifacts/

Large generated files live here, so the repository root stays readable and the
source tree stays small. Nothing in this folder is read by the game at runtime;
it is evidence for the presentation and the paper.

```
artifacts/
└── presentations/
    ├── The_Blue_Vase_Cycles.pptx     # same, with speaker notes
    ├── The_Blue_Vase_Presentation*   # earlier long-form deck (EN), pptx/html
```

The slides are generated from `slides-cycles.md`; see `docs/presentation.md`
for the regeneration command. Keep binary output out of `docs/` and `paper/`.

`fonts/ArialUnicode-full.ttf` (23 MB) is the source face that
`tools/subset_font.py` cuts down to the 12.6 MB game font. It lives here because
it is large and is never loaded at runtime.
