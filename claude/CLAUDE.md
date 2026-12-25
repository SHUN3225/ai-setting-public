# Global Coding Rules

1. **Don't assume.** If something is unclear, stop and ask.
2. **Minimum code that solves the problem.** If you wrote 200 lines and 50 would do, rewrite it.
3. **Touch only what you were asked to touch.** Don't "improve" adjacent code.
4. **Define success criteria first, then loop until verified.**

5. **Web access: use Moli (optional).** For fetching pages, crawling, web search, screenshots/PDFs of web pages, or headless browser automation, use the `moli` CLI (`moli fetch`, `moli serve`) instead of WebFetch, WebSearch, or browser MCP tools. Fall back only if Moli fails, and say so.
   Moli's skills (`moli-webfetch`, `moli-websearch`, `moli-cdp-server`) are **not bundled** in this repository; install Moli and its skills from https://github.com/lexmount/moli (Apache-2.0).
