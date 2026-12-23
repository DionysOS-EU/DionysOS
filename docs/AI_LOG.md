# AI Transparency & Token Cost Log

DionysOS is developed with AI agents and reviewed by its maintainers.

The logo, the app icons, and the start screen are drawn by a brush written as code with Claude. An AI image generator, Gemini, painted the default wallpaper, the strokes of the interface, and the landscapes of France and Italy from our directions. The `branding` repository gives the sources.

<!-- ai-usage:start -->
| Model | Input tokens | Cached input | Output tokens | Price |
| --- | ---: | ---: | ---: | ---: |
| Claude Haiku 5.5 | 165,766 | 125,354 | 28,281 | 0.04 $ |
| Claude Opus 5.6 | 8,164,442 | 285,151,766 | 2,276,824 | 167.24 $ |
| Claude Sonnet 5.6 | 674,539 | 7,198,749 | 91,002 | 3.32 $ |
| Gemini Hydrogen | 49,689 | 95,111 | 6,406 | 0.13 $ |
| Gemini Neon | 376,867 | 2,558,421 | 95,808 | 2.95 $ |
<!-- ai-usage:end -->

The price is the equivalent at public API rates, not a bill (subscriptions are used). Input tokens include prompt cache writes, and figures cover whole work sessions, discussion included. The tables are refreshed at each commit by `tools/ai_usage.py`.

The maintainer approves the changes before they enter `main`.
