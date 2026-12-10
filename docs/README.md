# CMU Style for Jekyll

A theme with a checkered past: GitHub Pages sites in CMU style, built from
Carnegie Mellon's web template and the
[Carnegie Mellon Web Kilt](https://webkilt.andrew.cmu.edu/1/){: .external}. Write your
docs in Markdown the way you already do, and build a home page from the
template's full-width sections; both match the rest of cmu.edu.
{: .text-intro}

## Use It

In your repository's `_config.yml`, name the theme and your site:

```yaml
remote_theme: cmu-web/cmu-web-jekyll-and-plaid@1.0.0-rc.3
title: Your Office or Project
description: A sentence about the site, for search engines and link previews
```

Then turn on GitHub Pages for the repository, building from the branch and
folder that hold your Markdown. If you build with GitHub Actions instead, name
your repository in `_config.yml` too (`repository: your-org/your-repo`), since
the footer's link to it uses the name. Every `.md` file becomes a page, and the first
heading in each is its title. A `README.md` becomes the home page.

## What You Get

| Markdown | On the Page |
| --- | --- |
| Each page | The CMU header with Home first, side navigation, breadcrumbs, footer |
| The first heading | The page's title, at the top with the breadcrumbs |
| Tables | Striped tables, full width, that stack on phones |
| Code blocks | Code boxes with a copy icon |
| `> [!NOTE]` and the other alerts | Labeled callouts |
| Other block quotes | The template's quotes |
| An HTML page with `layout: sections` | Full-width template sections: heroes, sections on gray, cards and panels |
| `images/preview.jpg` | The picture in link previews |

See [Writing Pages](writing.md) for each one, and the settings you can change.
