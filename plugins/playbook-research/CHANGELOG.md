# Changelog — playbook-research

## 0.1.0 — 2026-12-02
### Added
- `skills/firecrawl-market-research` (from `firecrawl/firecrawl-workflows`): market and company research with current, cited figures via Firecrawl.
- `skills/competitive-analysis-financial` (from `anthropics/financial-services`): competitive landscape decks, market maps and investment-memo style analysis.
- `skills/competitive-analysis-office` (from `claude-office-skills/skills`): general competitor comparison and intelligence reports.
### Decisions
- Both competitive-analysis skills were named `competitive-analysis` upstream; renamed with `-financial` / `-office` suffixes so they can coexist.
- Third-party skills copied unmodified apart from the `name:` rename; see each upstream repo for license and updates.
