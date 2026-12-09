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
      assert_includes home, 'https://www.cmu.edu/common/standard-v6/css/main.6.7.min.css'
      assert_includes home, 'cmu-web-kilt'
      assert_includes home, "Andrew Carnegie&#39;s Project"
      assert_includes home, 'href="/getting-started.html"', 'links between Markdown files become page links'
      assert_includes home, 'data-cmu-menu="closed"', 'the menu starts closed by default'
      refute_includes home, 'googletagmanager', 'a site without cmu.google_tag loads no analytics'

      page = File.read(File.join(out, 'getting-started.html'))
      assert_match %r{<title>Getting Started}, page, 'the first heading is the title'
      assert_includes page, '<table'
    end
  end

  def test_a_logo_goes_right_of_the_name
    site = SITE.merge('_config.yml' => SITE['_config.yml'] + "cmu:\n  logo: images/logo.svg\n")
    build(site) do |out|
      home = File.read(File.join(out, 'index.html'))
      assert_match %r{</div><a href="/" tabindex="-1" aria-hidden="true"><img src="/images/logo.svg" alt=""></a>}, home,
                   'a logo that goes home follows the name with no space, and screen readers skip it'
    end
    site = SITE.merge('_config.yml' => SITE['_config.yml'] + "cmu:\n  logo: images/logo.svg\n  logo_url: https://example.edu/\n  logo_alt: The Example Office\n")
    build(site) do |out|
      assert_includes File.read(File.join(out, 'index.html')),
                      '</div><a href="https://example.edu/"><img src="/images/logo.svg" alt="The Example Office"></a>'
    end
  end

  def test_a_page_under_another_goes_through_it
    site = SITE.merge(
      'catalog.md' => "# Catalog\n\nSee [Letters](letters.md).\n",
      'letters.md' => "---\nnav_parent: catalog.md\nnav_exclude: true\n---\n# Letters\n"
    )
    build(site) do |out|
      page = File.read(File.join(out, 'letters.html'))
      assert_match %r{<a href="/catalog.html">Catalog</a>&nbsp;&rsaquo;&nbsp;Letters}, page,
                   'the breadcrumbs go through the parent'
      assert_includes page, '<li class="active"><a href="/catalog.html">Catalog</a></li>', "the parent's tab stays marked"
      refute_match %r{<li[^>]*><a href="/letters.html">}, page, 'the page itself stays out of the tabs'
    end
  end

  def test_the_navigation_starts_with_home
    build(SITE) do |out|
      home = File.read(File.join(out, 'index.html'))
      assert_match %r{<nav id="nav">\s*<ul>\s*<li class="active"><a href="/" aria-current="page">Home</a></li>\s*<li><a href="/getting-started.html">}, home,
                   'Home comes first and is marked on the home page'
      page = File.read(File.join(out, 'getting-started.html'))
      assert_match %r{<nav id="nav">\s*<ul>\s*<li><a href="/">Home</a></li>}, page, 'Home comes first on other pages'
    end
    site = SITE.reject { |name| name == 'README.md' }.merge('index.md' => "---\nnav_title: Overview\n---\n# Welcome\n")
    build(site) do |out|
      assert_includes File.read(File.join(out, 'getting-started.html')), '<li><a href="/">Overview</a></li>',
                      "the home page's nav_title labels its tab"
    end
    site = SITE.merge('_config.yml' => SITE['_config.yml'] + "baseurl: /project\n")
    build(site) do |out|
      assert_includes File.read(File.join(out, 'getting-started.html')), '<li><a href="/project/">Home</a></li>',
                      "a site at a subpath links its own home page"
    end
  end

  def test_the_theme_script_is_copied_into_the_site
    build(SITE) do |out|
      assert File.file?(File.join(out, 'assets/js/jekyll-and-plaid.js'))
    end
  end
end
