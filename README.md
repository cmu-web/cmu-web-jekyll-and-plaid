# Jekyll & Plaid

Jekyll & Plaid is a GitHub Pages theme in Carnegie Mellon style: Markdown
docs and full-width pages built from Carnegie Mellon's web template and the
[Carnegie Mellon Web Kilt](https://webkilt.andrew.cmu.edu/). This is release
line 1, on CMU's new web template (cmu_base); line 0, on the previous
template, is on the `0.x` branch.

Docs: https://themes.andrew.cmu.edu/jekyll-and-plaid/

[![Jekyll & Plaid at work: a full-width page with a photo hero, under CMU's black header and red logo square.](docs/images/in-use.jpg)](https://themes.andrew.cmu.edu/jekyll-and-plaid/)

## Install

In your repository's `_config.yml`:

```yaml
remote_theme: cmu-web/cmu-web-jekyll-and-plaid@1.0.0-rc.10
title: Your Office or Project
description: A sentence about the site, for search engines and link previews
```

Turn on GitHub Pages for the repository, and each Markdown file becomes a
page in CMU's template. The docs cover writing pages, full-width layouts and
the settings. For a site you build yourself with Jekyll 4, use
[the gem](packages/jekyll/README.md); [Deployment](DEPLOYMENT.md) has both
ways in.
