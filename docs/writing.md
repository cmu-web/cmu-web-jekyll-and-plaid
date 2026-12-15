---
nav_order: 1
---

# Writing Pages

Write ordinary Markdown. These are the pieces that change on the way to the
page.
{: .text-intro}

## Which Files Become Pages

GitHub Pages builds from your repository's root or its `/docs` folder; choose
which in the repository's Pages settings. Use `/docs` when the repository holds
anything besides the docs: only what's in that folder becomes the site.
Put a `README.md` in it for the home page: GitHub shows the same file when
someone browses the folder, so it serves as the docs' index in both places.
The repository's own README stays the front door for people working on the
code.

Building from the root, every `.md` file becomes a page. Leave files and
folders out with `exclude` in `_config.yml`:

```yaml
exclude: [CONTRIBUTING.md, tools/]
```

To leave out a single page, give it `published: false` in its front matter.

## The Top of a Page

A page's first `#` heading is its title, at the top of the page in large
type, with the breadcrumbs under it: Home, then the page. The first
paragraph under it can be a lead, the template's larger intro text. Put
`{: .text-intro}` on the line right after it:

```markdown
# Race Rules

Every buggy passes inspection before its first heat.
{: .text-intro}
```

## Navigation

The header lists your site's pages after Home, which links to the home page
and is marked as the current page there. The side navigation lists the same
pages under your site's name: at the right of every page, and on phones,
folded up under the page's title, above the content. The university footer
lists them too, as its site map.

Every page with a title appears in both. To order them, give a page
`nav_order` in its front matter; to build a page without listing it, such
as one you link to from another page, give it `nav_exclude: true`.

```yaml
---
nav_order: 2
---
```

The header has room for four or five pages after Home. To move a page out
of the main navigation, give it `nav_secondary: true`. The side navigation
and the footer list it after the others:

```yaml
---
title: About
nav_secondary: true
---
```

To give a page a shorter label than its title on its header tab and in
the breadcrumbs, give it `nav_title`. Its heading, its browser title, the
side navigation and the header's dropdowns keep the title. On the home page, `nav_title` renames Home; a
`README.md` with front matter also takes `permalink: /` to stay the home page:

```yaml
---
title: Heats and Roll Times
nav_title: Heats
---
```

To put a page under another, such as a page that a catalog or an index
links to, give it `nav_parent` with that page's file name. The side
navigation lists it under the parent, the breadcrumbs go through the
parent, and the parent's item in the header opens a menu: the parent
first, by its full title, then the pages under it. Give the parent a
short `nav_title` for its tab and a longer `title` for the menu (e.g.,
"Rules" and "Race Rules"). Add `nav_exclude` to leave a page out of the
side navigation and the menu:

```yaml
---
title: Buggy Inspection
nav_parent: rules.md
---
```

To list the navigation in one place instead, name the pages in order in
`_config.yml`; the list replaces `nav_order` and `nav_exclude`:

```yaml
cmu:
  nav: [writing.md, setup.md, faq.md]
```

### Utility Bar

The utility bar is for audience links, such as Current Students and Alumni.
It sits over the header on a wide screen and at the end of the menu on
phones, and it draws more attention than the main navigation, so keep your
own pages and other links out of it. Most sites leave it out; without
`cmu.utility`, the header starts with the template's thin red line. Like the
template's own utility links, these get no mark for another site:

```yaml
cmu:
  utility:
    - title: Current Students
      url: https://www.cmu.edu/current-students
    - title: Alumni
      url: https://www.cmu.edu/engage/alumni/
```

### Parent Office

If your site belongs to a larger office, name it as the `parent`. It comes
first in the breadcrumbs, and the footer links to it under your office's
name, with the Web Kilt's mark for a link to another site:

```yaml
cmu:
  parent:
    title: Your Department
    url: https://www.cmu.edu/your-department/
```

## Footer

The footer starts with your office's own section, on black: its name, a
Contact Us link, its address and phone, and an optional note in large type
beside them. Under it is the university's footer: Carnegie Mellon's address,
your site map in its columns, Back to top and the university's legal links.
Set your office's details in `_config.yml`; every line is optional:

```yaml
cmu:
  footer:
    office: Your Office
    note: Heats begin April 16
    address: ["Hunt Library, Room 300", 4909 Frew Street, "Pittsburgh, PA 15213"]
    phone: 412-268-0000
    email: your-office@andrew.cmu.edu
    email_subject: Spring Carnival Sweepstakes Question
    links_title: More From Your Office
    links:
      - title: Your Office's Main Site
        url: https://www.cmu.edu/your-office/
      - title: Register a Team
        url: https://forms.example.edu/register
        under: teams.md
        new_tab: true
```

The email becomes a Contact Us link; `email_subject` fills in the subject of
the message it starts. The note is one short line, such as an event's
dates.

The site map has a column for each main page in the header, its heading
linking to the page, with the pages under it (`nav_parent`) listed below.
Home stays out. The template lays out four columns; keep to four. The site
map can differ from the header: to list a page in another page's column
while it keeps its own tab, give it `footer_parent`, named like
`nav_parent`.

Your `links` get a column of their own after your pages, under
`links_title`; a link to another site gets the Web Kilt's mark for one. A
link with `under` goes in that page's column instead, after its pages: name
the page's file, as in `nav_parent`. `new_tab: true` opens a link in a new
tab, such as your site's form on another service.

For no office section at all, so the page ends on its last section and the
university's footer, set `prefooter: false`. The site map stays.

## Tables

Tables fill the page's width, with a black rule under the header row and
striped rows. On a narrow screen, each row becomes a card, with each cell's
column heading above its value.

| Setting | What It Does | Default |
| --- | --- | --- |
| `title` | Your site's name, in the header, the side navigation and the footer | Required |
| `description` | What search engines and link previews show for pages without their own | None |
| `cmu.footer` | Your office's name, address, phone, email and links, in the footer | `title` |
| `cmu.footer.email_subject` | The subject of the message the Contact Us link starts | None |
| `cmu.footer.note` | One line in large type beside your office's details | None |
| `cmu.footer.links_title` | The heading of the site map's column for `cmu.footer.links` | "Links" |
| `cmu.footer.prefooter` | `false` leaves your office's section out of the footer | `true` |
| `cmu.utility` | Audience links in the utility bar, over the header | None |
| `cmu.nav` | The pages in the navigation, in order | Every page with a title |
| `cmu.parent` | The office your site belongs to, first in the breadcrumbs | None |
| `cmu.kit` | The [Web Kilt](https://webkilt.andrew.cmu.edu/1/){: .external} release to load | `1.0.0-rc.7` |
| `cmu.kit_url` | A folder to load the kit's `css/` and `js/` from instead | None |
| `cmu.css` | Your site's own stylesheets, loaded after the kit | None |
| `cmu.preview` | The link preview image | `images/preview.jpg`, if there is one |
| `cmu.preview_alt` | The preview image's alt text | "Your Site's home page." |
| `cmu.google_tag` | A Google tag to load on every page | None |

## Code

Each code block gets a box with a copy icon in its corner.

```bash
git add docs/writing.md
git commit -m "docs: add Writing Pages"
```

## Callouts

GitHub's alert syntax becomes a labeled callout:

> [!NOTE]
> Pages publish a minute or two after you push.

> [!TIP]
> Start each page with a `#` heading; it becomes the page's title.

> [!IMPORTANT]
> Use made-up names and data in examples, never real people's.

> [!WARNING]
> Anything in a public repository's Pages site is public.

> [!CAUTION]
> Don't put passwords or keys in your docs.

Any other block quote stays a quote, with the template's red quote mark. Put the speaker in a `<cite>` on the quote's last line:

> Hit the hill hard and the pushers will do the rest.
> <cite><strong>Andrew Carnegie</strong><br>Driver, Buggy Team</cite>

## Calls to Action

A call to action leads to the next step on your site, at the end of the
section it follows: the template's red tile with a white arrow. Put the
`Button` class right after the link and the row's classes on the next line:

[See the Example Page](example.html){: .Button}
{: .Buttons .Buttons--alt}

```markdown
[See the Heats](heats.html){: .Button}
{: .Buttons .Buttons--alt}
```

In an HTML page, the same call to action is a `Button` in a
`Buttons Buttons--alt` row:

```html
<div class="Buttons Buttons--alt"><a class="Button" href="heats.html">See the Heats</a></div>
```

Start its words with a verb, in Title Case. A call to action goes to a page
on your site or to one of your site's own forms, even when the form is on
another service, such as a sign-up form. A link to any other site stays an
ordinary link in a sentence, with the Web Kilt's `external` class:

```markdown
Teams follow the [race rules](https://example.edu/rules){: .external}.
```

## Section Breaks

A line of three hyphens draws the template's red divider. Use it between
parts of a long page that look alike, not after every section:

```markdown
---
```

## Full-Width Pages

Markdown pages have the side navigation at the right. For a page with
full-width sections, such as a home page with a hero, sections on gray and a
call-to-action panel, use the `sections` layout and write the page in HTML
with the template's sections and the kit's components. It keeps your site's
header, navigation and footer:

```html
---
layout: sections
title: Spring Carnival Sweepstakes
description: Heats, teams and roll times for this year's races.
---
<section class="Hero theme-dark">
  <div class="Hero__wrapper">
    <div class="Hero__background"><img src="images/hill-1.jpg" alt="Buggies at the Hill 1 start."></div>
    <div class="Hero__main-content Common flush">
      <h1>Spring Carnival Sweepstakes</h1>
    </div>
  </div>
</section>
{% raw %}{% include cmu/breadcrumbs.html %}{% endraw %}
<section class="Section">
  <div class="Section__header flush"><h2>Register a Team</h2></div>
  <div class="Section__main flush">
    <div class="Common flush"><p>Any student organization can enter a team.</p></div>
  </div>
</section>
```

The breadcrumbs go first on the page. On a page with a hero, include
`cmu/breadcrumbs.html` right after the hero to put them there instead, as
above; `breadcrumbs: false` in the front matter leaves them off. The
template's script runs carousels and folded sections on every page. On any
page, a `description` becomes what search engines and link previews show.
The [example page](example.html) shows a few sections together.

## Link Previews

When someone shares a page in Slack, Teams or a social post, the preview
shows the page's title, its `description` (or the site's) and a picture.
The theme writes the tags for you. For the picture, take a screenshot of the
top of your home page at 1200 × 630 pixels, header and all, and save it as
`images/preview.jpg`; the theme finds it there. Describe it in
`_config.yml`:

```yaml
cmu:
  preview_alt: "Spring Carnival Sweepstakes' home page: this year's heats, beside a photo of the Hill 1 start."
```

The Web Kilt's [Link Previews](https://webkilt.andrew.cmu.edu/1/previews.html){: .external}
page covers the picture in more detail. A page that's dated and has an
`author` in its front matter is shared as an article.

## Analytics

To measure your site with Google Analytics, give the theme your Google tag's
ID in `_config.yml`, and every page loads the tag:

```yaml
cmu:
  google_tag: GTM-XXXXXXXX
```

Without it, the theme loads no analytics.

## What's Different From Release Line 0

Release line 1 of the theme is built on CMU's new web template, the one
the university's Drupal sites use. Line 0 stays on the previous template.
Line 1 is a new layout, not a restyling of line 0. These are the
differences:

| Line 0 | Line 1 |
| --- | --- |
| `cmu.roof` sets the strip across the top | The template has one header, black with CMU's red logo; there's no setting |
| `description` shows under the site's name | The template's header has no subtitle; `description` is the meta description only |
| `cmu.logo`, `cmu.logo_url` and `cmu.logo_alt` add a unit logo | CMU's logo is the only one in the header |
| `cmu.menu_open` opens the menu on a wide screen | The header lists every page on a wide screen |
| `nav_secondary` puts a page in the menu only | It keeps a page out of the header and the footer; the side navigation lists it last |
| `nav_parent` keeps the parent's tab marked | The parent's tab opens a menu of its pages, and the side navigation lists the page under its parent |
| `nav_links` go in the menu, or in the header with `tab: true` | There's no `nav_links`; put other sites in `cmu.footer.links` |
| The footer links to the site's GitHub repository; `github_link: false` leaves it out | The site links only to what you list; add the repository to `cmu.footer.links` |
| `cmu.office` names the office in the footer | Use `cmu.footer.office` |
| `cmu.footer.address` defaults to CMU's address | The university's footer always has CMU's address; yours shows only when set |
| The footer's links start with your pages | The university footer's columns are your site map, without Home |
| `carousel: true` loads the slideshow script | The template's script runs on every page |
| Full-width pages use the previous template's sections | Rewrite them with the new template's sections; see the [Web Kilt](https://webkilt.andrew.cmu.edu/1/components.html){: .external} |
| A call to action is a link with the `cta` class | A `Button` in a `Buttons Buttons--alt` row; see [Calls to Action](#calls-to-action) |
| Markdown `##` headings get a line above them | Headings have no line; use a section break where one belongs |
