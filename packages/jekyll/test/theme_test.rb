# frozen_string_literal: true

require 'minitest/autorun'
require 'tmpdir'
require 'fileutils'
require 'jekyll'

# Builds a small Markdown site with the theme, the way someone using the gem
# would, and checks the pages come out in CMU's template
class ThemeTest < Minitest::Test
  def build(files)
    Dir.mktmpdir('jekyll-and-plaid') do |directory|
      source = File.join(directory, 'site')
      files.each do |name, text|
        FileUtils.mkdir_p(File.dirname(File.join(source, name)))
        File.write(File.join(source, name), text)
      end
      config = Jekyll.configuration('source' => source, 'destination' => File.join(directory, '_site'), 'quiet' => true)
      Jekyll::Site.new(config).process
      yield File.join(directory, '_site')
    end
  end

  SITE = {
    '_config.yml' => <<~YAML,
      title: Andrew Carnegie's Project
      description: A line under the name
      theme: cmu-web-jekyll-and-plaid
      plugins:
        - jekyll-default-layout
        - jekyll-optional-front-matter
        - jekyll-readme-index
        - jekyll-relative-links
        - jekyll-titles-from-headings
    YAML
    'README.md' => "# Welcome\n\nSee [Getting Started](getting-started.md).\n",
    'getting-started.md' => "# Getting Started\n\n| One | Two |\n| --- | --- |\n| a | b |\n"
  }.freeze

  def test_a_markdown_site_comes_out_in_the_template
    build(SITE) do |out|
      home = File.read(File.join(out, 'index.html'))
      assert_includes home, 'https://www.cmu.edu/themes/custom/cmu_base/dist/assets/all.css'
      assert_includes home, 'https://cdn.jsdelivr.net/gh/cmu-web/cmu-web-kilt@1.0.0-rc.7/css/cmu-cms.css'
      assert_includes home, "Andrew Carnegie&#39;s Project"
      assert_includes home, 'href="/getting-started.html"', 'links between Markdown files become page links'
      assert_includes home, '<a class="Header__mega-link" href="/" aria-current="page"><span class="menu-no-wrap">Home</span></a>',
                      'Home comes first in the header and is current on the home page'
      refute_includes home, 'class="Breadcrumbs"', 'the home page has no breadcrumbs'
      refute_includes home, 'googletagmanager', 'a site without cmu.google_tag loads no analytics'

      page = File.read(File.join(out, 'getting-started.html'))
      assert_match %r{<title>Getting Started}, page, 'the first heading is the title'
      assert_match %r{<div class="ContentSidebar__header flush">\s*<h1 id="getting-started">Getting Started</h1>}, page,
                   'the first heading moves to the top of the page'
      assert_equal 1, page.scan('<h1').size, 'the page has one h1'
      assert_includes page, '<div class="Table__stack"><table>'
      assert_includes page, '<a class="Header__mega-link" href="/"><span class="menu-no-wrap">Home</span></a>'
      assert_includes page, '<a aria-current="page">Getting Started</a>', 'the breadcrumbs end with the page'
      assert_includes page, '<a class="link-underline-swipe" href="/getting-started.html" aria-current="page">Getting Started</a>',
                      'the side navigation marks the page'
    end
  end

  def test_home_takes_the_home_page_label_and_the_kit_a_local_folder
    site = SITE.merge(
      '_config.yml' => SITE['_config.yml'] + "cmu:\n  kit_url: http://127.0.0.1:3101\n",
      'README.md' => "---\nnav_title: Overview\npermalink: /\n---\n# Welcome\n"
    )
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      assert_includes home, '<span class="menu-no-wrap">Overview</span>'
      assert_includes home, 'href="http://127.0.0.1:3101/css/cmu-cms.css"'
      assert_includes home, 'src="http://127.0.0.1:3101/js/cmu-app.js"'
    end
  end

  def test_the_site_s_own_stylesheets_load_after_the_kit
    site = SITE.merge('_config.yml' => SITE['_config.yml'] + "baseurl: /project\ncmu:\n  css: [/css/site.css, https://example.com/more.css]\n")
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      kit = home.index('/css/cmu-app.css')
      site_sheet = home.index('<link href="/project/css/site.css" rel="stylesheet">')
      refute_nil site_sheet, 'a site stylesheet goes under the baseurl'
      assert_operator site_sheet, :>, kit, 'the site stylesheet comes after the kit'
      assert_includes home, '<link href="https://example.com/more.css" rel="stylesheet">'
    end
  end

  def test_a_page_under_another_goes_through_it
    site = SITE.merge(
      'catalog.md' => "# Catalog\n\nSee [Letters](letters.md).\n",
      'letters.md' => "---\nnav_parent: catalog.md\n---\n# Letters\n"
    )
    build(site) do |out|
      page = File.read(File.join(out, 'letters.html'))
      assert_match %r{<a href="/catalog.html">Catalog</a> /\s*<a aria-current="page">Letters</a>}, page,
                   'the breadcrumbs go through the parent'
      assert_includes page, '<li class="menu-item menu-item--active-trail">', "the parent's header item stays marked"
      refute_includes page, '<a class="Header__mega-link" href="/letters.html"', 'the page itself stays out of the header'
      assert_match %r{aria-label="Toggle submenu" aria-expanded="true"></button>\s*<div class="Subnav__nested">\s*<ul>\s*<li><a class="link-underline-swipe" href="/letters.html" aria-current="page">},
                   page, 'the side navigation lists the page under its parent, open'
      assert_match %r{<p><a href="/catalog.html">Catalog</a></p>\s*<ul>\s*<li><a href="/letters.html">Letters</a></li>},
                   page, "the site map lists the page under its parent's column"
      assert_match %r{<button class="Header__mega-toggle" aria-expanded="false" aria-controls="menu-catalog-html"><span class="menu-no-wrap">Catalog</span></button>\s*<div id="menu-catalog-html" class="Header__mega">},
                   page, "the parent's item opens a menu"
      assert_match %r{<ul>\s*<li><a href="/catalog.html">Catalog</a></li>\s*<li><a href="/letters.html" aria-current="page">Letters</a></li>\s*</ul>},
                   page, 'the menu lists the parent first, then the page, marked'
    end
  end

  def test_the_parent_s_menu_link_is_its_full_title
    site = SITE.merge(
      'catalog.md' => "---\ntitle: The Whole Catalog\nnav_title: Catalog\n---\n# The Whole Catalog\n",
      'letters.md' => "---\nnav_parent: catalog.md\ntitle: Letters to the Editor\nnav_title: Letters\n---\n# Letters to the Editor\n"
    )
    build(site) do |out|
      page = File.read(File.join(out, 'catalog.html'))
      assert_includes page, '<span class="menu-no-wrap">Catalog</span></button>', 'the tab takes nav_title'
      assert_includes page, '<li><a href="/letters.html">Letters to the Editor</a></li>', 'the dropdown takes the title'
      assert_includes page, 'aria-current="page">The Whole Catalog</a></span>', 'the side navigation takes the title'
      assert_includes page, '<span class="link">Letters to the Editor</span>', "the side navigation takes a child's title"
      assert_includes page, '<li><a href="/catalog.html" aria-current="page">The Whole Catalog</a></li>', 'the menu takes the title'
      assert_includes page, '<a aria-current="page">Catalog</a>', 'the breadcrumbs take nav_title'
      letters = File.read(File.join(out, 'letters.html'))
      assert_match %r{<a href="/catalog.html">Catalog</a> /\s*<a aria-current="page">Letters</a>}, letters,
                   "the breadcrumbs name the parent by its nav_title"
      home = File.read(File.join(out, 'index.html'))
      assert_includes home, '<a class="Header__mega-link" href="/getting-started.html"', 'a page with nothing under it stays a link'
    end
  end

  def test_links_and_contact_go_in_the_footer
    site = SITE.merge('_config.yml' => SITE['_config.yml'] + <<~YAML)
      cmu:
        parent:
          title: Student Activities
          url: https://www.cmu.edu/student-activities/
        footer:
          office: The Sweepstakes Committee
          note: Heats begin April 16
          email: buggy@example.edu
          email_subject: Buggy Question & Answer
          address: ["Hunt Library, Room 300", "Pittsburgh, PA 15213"]
          links:
            - title: Buggy on YouTube
              url: https://www.youtube.com/
            - title: Race Rules
              url: /getting-started.html
    YAML
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      assert_includes home, '<h3 class="h3">The Sweepstakes Committee</h3>'
      assert_includes home, '<a class="link-underline" href="mailto:buggy@example.edu?subject=Buggy%20Question%20%26%20Answer">Contact Us</a>',
                      'the subject is URL-encoded, with %20 for spaces'
      assert_includes home, '<a class="link-underline external" href="https://www.cmu.edu/student-activities/">Student Activities</a>'
      assert_includes home, '<p>Hunt Library, Room 300<br>Pittsburgh, PA 15213</p>'
      assert_includes home, '<p class="h2">Heats begin April 16</p>', 'the note goes beside the office'
      refute_includes home, 'class="Router"', 'the PreFooter has no list of pages'
      assert_match %r{<div class="Footer__nav">\s*<div>\s*<p><a href="/getting-started.html">Getting Started</a></p>},
                   home, 'the site map starts with the pages, without Home'
      assert_match %r{<p>Links</p>\s*<ul>\s*<li><a class="external" href="https://www.youtube.com/">},
                   home, "the footer's links get a column after the pages"
      assert_match %r{<div></div>\s*<div><button class="Button Button--alt Footer__back-to-top">Back to top</button></div>\s*</div>},
                   home, 'with fewer than four columns, Back to top has the fourth to itself'
      assert_includes home, '<li><a class="external" href="https://www.youtube.com/">Buggy on YouTube</a></li>',
                      'a link to another site gets the external mark'
      assert_includes home, '<li><a href="/getting-started.html">Race Rules</a></li>', 'a link on the site does not'
      refute_includes home, 'Header__mega-link" href="https://www.youtube.com/"', 'footer links stay out of the header'
    end
  end

  def test_a_footer_link_can_go_under_a_page
    site = SITE.merge('_config.yml' => SITE['_config.yml'] + <<~YAML)
      cmu:
        footer:
          links:
            - title: Register a Team
              url: https://forms.example.edu/register
              under: getting-started.md
              new_tab: true
    YAML
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      assert_match %r{<p><a href="/getting-started.html">Getting Started</a></p>\s*<ul>\s*<li><a class="external" href="https://forms.example.edu/register" target="_blank" rel="noopener">Register a Team</a></li>\s*</ul>},
                   home, "the link goes in its page's column, in a new tab"
      refute_includes home, '<p>Links</p>', 'no Links column for links placed under a page'
      assert_match %r{</ul>\s*</div>\s*<div></div>\s*<div></div>\s*<div><button class="Button Button--alt Footer__back-to-top">Back to top</button></div>\s*</div>},
                   home, 'one column, two empty ones, then Back to top in the fourth'
    end
  end

  def test_a_page_can_go_under_another_in_the_footer_only
    site = SITE.merge('rules.md' => "---\nfooter_parent: getting-started.md\n---\n# Rules\n")
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      assert_match %r{<p><a href="/getting-started.html">Getting Started</a></p>\s*<ul>\s*<li><a href="/rules.html">Rules</a></li>},
                   home, "the page goes in the other page's column"
      refute_includes home, '<p><a href="/rules.html">', 'the page gets no column of its own'
      assert_includes home, '<a class="Header__mega-link" href="/rules.html"', 'the page keeps its header tab'
    end
  end

  def test_back_to_top_ends_a_fourth_column
    site = SITE.merge(
      'teams.md' => "# Teams\n",
      'races.md' => "# Races\n",
      'rules.md' => "# Rules\n"
    )
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      assert_match %r{<button class="Button Button--alt Footer__back-to-top">Back to top</button>\s*</div>\s*</div>},
                   home, 'Back to top ends the fourth column'
      refute_includes home, '<div></div>', 'no empty columns'
    end
  end

  def test_the_footer_has_no_subject_or_repository_link_by_default
    build(SITE) do |out|
      home = File.read(File.join(out, 'index.html'))
      refute_includes home, 'mailto:', 'no email, no Contact Us'
      refute_includes home, 'on GitHub', 'the footer links only to what the site lists'
      refute_includes home, 'class="h2"', 'no note, no large line'
      assert_equal 1, home.scan('Footer__back-to-top').size, 'one Back to top'
      assert_includes home, %(<h3 class="h3">Andrew Carnegie's Project</h3>), 'the office defaults to the title'
    end
  end

  def test_audience_links_go_in_the_utility_bar_and_the_menu
    site = SITE.merge(
      '_config.yml' => SITE['_config.yml'] + <<~YAML,
        cmu:
          utility:
            - title: Current Students
              url: https://www.cmu.edu/current-students
            - title: Alumni
              url: https://www.cmu.edu/engage/alumni/
      YAML
    )
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      assert_match %r{<header class="Header Header--college">\s*<div class="Header__utility">\s*<nav aria-label="More links">\s*<ul class="Header__audience">},
                   home, 'the utility bar comes first in the header'
      assert_match %r{</ul>\s*<div class="Header__utility Header__utility--mobile">\s*<ul class="Header__audience">}, home,
                   'a copy ends the menu, for phones'
      assert_equal 2, home.scan('<a class="link-underline-swipe" href="https://www.cmu.edu/current-students">Current Students</a>').size,
                   'a utility link to another site gets no mark'
      assert_equal 2, home.scan('<a class="link-underline-swipe" href="https://www.cmu.edu/engage/alumni/">Alumni</a>').size
    end
  end

  def test_secondary_pages_go_in_the_side_navigation_only
    site = SITE.merge('heats.md' => "---\nnav_secondary: true\n---\n# Heats and Roll Times\n")
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      refute_includes home, 'Header__utility', 'a secondary page stays out of the utility bar'
      refute_includes home, '<a class="Header__mega-link" href="/heats.html"', 'and leaves the main navigation'
      assert_includes home, '<a class="link-underline-swipe" href="/heats.html">Heats and Roll Times</a>',
                      'the side navigation lists it'
      refute_includes home, '<a href="/heats.html">Heats and Roll Times</a></p>', 'it gets no site map column'
    end
  end

  def test_a_site_without_utility_links_has_no_utility_bar
    build(SITE) do |out|
      refute_includes File.read(File.join(out, 'index.html')), 'Header__utility'
    end
  end

  def test_the_footer_can_drop_the_prefooter
    site = SITE.merge('_config.yml' => SITE['_config.yml'] + "cmu:\n  footer:\n    prefooter: false\n")
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      refute_includes home, 'region-prefooter', 'no PreFooter'
      assert_includes home, '<div class="Footer__nav">', 'the site map stays'
    end
  end

  def test_the_theme_script_is_copied_into_the_site
    build(SITE) do |out|
      assert File.file?(File.join(out, 'assets/js/jekyll-and-plaid.js'))
    end
  end
end
