# HMI · Mathematics

A static Quarto website for Hugo Martínez Ibarra. The landing page leads to Research, Projects, Mathematical Notes and Teaching. The CV page provides the curriculum vitae and both theses. Research pairs each thesis download with a summary.

## Preview and render

Install the free Quarto CLI for your operating system from the [official download page](https://quarto.org/docs/get-started/). On Windows, run the installer and open a new PowerShell window so that `quarto` is on the path. This project was developed with Quarto 1.11.9. Its QMD files use Markdown, LaTeX and a small Lua filter. Quarto supplies Pandoc, Sass and the Lua runtime.

From this directory, run

```sh
quarto check
quarto preview
```

Preview opens the local site and reloads pages as you edit. Use Ctrl+C in the terminal to stop it. Quarto's checks also report on optional tools for computational notebooks and PDF generation. The HTML site builds with the Quarto CLI alone.

To generate the files that a static host would serve, run

```sh
quarto render
```

The output is in `_site/`. Use the HTTP preview when testing navigation and theme persistence. Quarto saves the theme choice in browser storage for that origin.

## Edit the site

| Change | Where to edit |
| --- | --- |
| Public name | Set `owner.name` in `_variables.yml`. Home, About and CV use the same value. |
| Identity and biography | Update the HMI title, navbar and footer in `_quarto.yml`, the homepage browser title in `index.qmd`, the SVG marks in `assets/logo/`, and the text in `about.qmd` and `cv.qmd`. |
| Research | Edit `research/index.qmd`. Keep research questions, past work and verified results clearly distinguished. |
| Project | Add a `##` heading and a concise question, approach and status in `projects/index.qmd`. Give each public figure alt text. |
| Note | Add a QMD file to `notes/`. When ready to release it, add its path to the exceptions in `.gitignore`, to `project.render` in `_quarto.yml`, and to the Notes listing in `notes/index.qmd`. For a tagged contribution, also add it to the Philosophy listing. Start each listing path with `./`, relative to the page containing it. |
| Philosophy | Edit the canonical wording and Home summaries in `_data/principles.json`, and the scientific credo in `philosophy.qmd`. The stable heading IDs are used by the cycle, section headers and contribution links. |
| Teaching | Edit `teaching.qmd` to add confirmed teaching experience and public resources. The primary navigation and homepage Teaching card link to it. |
| Contact | Add public contact details to `contact.qmd`. The footer links to this page. |
| Design & Inspiration | Edit the illustrated essay, references and symbol interpretations in `design.qmd`. The footer and the Philosophy page link to it. |
| New top-level page | Add its QMD path to `.gitignore` as an exception and to `project.render` in `_quarto.yml`. Link to it from the appropriate page, navbar or footer. |

### Update the CV or a thesis

Replace the relevant PDF under `documents/`, keep its public filename, and run `quarto render`.

| Filename | Linked from |
| --- | --- |
| `public-cv.pdf` | CV. The filter in `filters/public-cv.lua` shows the download when the file exists. |
| `masters-thesis.pdf` | CV and Research, with the English title on Research. |
| `bachelors-thesis.pdf` | CV and Research, with the original Spanish title on Research. |

The project resources and Git ignore rules allow these three named documents. Keep other application materials outside the project. To withdraw a thesis, remove its links in `cv.qmd` and `research/index.qmd` as well as its resource entry in `_quarto.yml`. When withdrawing a PDF, check the rendered output for old copies before deployment.

### Write a mathematical note

Use `notes/conditional-expectation.qmd` as a working example. Start a new note with its own title and a one-sentence description.

```markdown
---
title: "A finite probability space"
description: "Computing an expectation by summing over a finite set."
---

Let $X$ be a real-valued random variable on a finite probability space.
If its distinct values are $x_1,\ldots,x_n$, then

$$
\mathbb E[X]=\sum_{i=1}^n x_i\,\mathbb P(X=x_i).
$$
```

Use relative QMD links such as `[Research](../research/index.qmd)` from a note. Quarto resolves these to HTML during the build. For handwritten HTML inside a QMD page, use a Pandoc raw HTML block and link to the rendered path.

## Visual identity

The [design essay](design.qmd) explains the four symbols and their section colours. The [principle registry](_data/principles.json) points to each original SVG. Notes can use the `principles` metadata field, and individual research or project entries can use `principle-entries`.

`themes/modernism.scss` defines the cream, teal, pink, ochre and carmine light theme. `themes/obsidian.scss` defines the obsidian surfaces, jade and turquoise accents and subdued dark cards. Each file supplies Quarto theme variables and colour tokens for the custom layout. A native Quarto switch controls both themes. Light is the first-visit default.

`styles.css` controls typography, focus outlines, layout, card illustrations and responsive breakpoints. STIX Two Text, Source Sans 3, JetBrains Mono and MathJax load from the site itself. Distribution URLs and license notices are in [assets/vendor/SOURCES.md](assets/vendor/SOURCES.md).

The homepage treats the two 4×4 greca studies in `assets/geometry/` as decorative. The [design essay](design.qmd) displays both originals with descriptions and labelled swatches. The native themes and the fixed palette samples share the colour maps in `themes/_palettes.scss`. The essay uses the existing principle filter to insert the same four symbols as the credo.

The tile inspector in `assets/mosaic-inspector.js` reads the two SVGs over local HTTP or static hosting. Each tile group supplies its translation, rotation, background and stroke, and references a named path in `defs`. Edit the original SVGs to change a tile. The viewer crops the actual drawings and reads out the path commands. The illustrated essay, equations and references are available without the inspector.

## Owner review before publication

- Check future updates to degree dates, teaching roles and employment against the latest CV. The qualifications on the CV page give diploma award dates.
- Review the scientific credo and its historical gloss. The Philosophy page links to the documented entry for the Nahuatl expression.
- Approve any contact details, PDF, project links and figures added to the site. Check each download directly in the rendered preview.
- Compare the light and dark layouts on a phone and desktop. Tab through the header and cards, open the mobile menu with the keyboard, follow the Notes listing, and check the displayed equations.

## GitHub Pages

In a public repository, visitors can download files from the source branch as soon as it is pushed. Review the CV and both theses before that first push. The project lists its public source files in `.gitignore` and its pages and additional resources in `_quarto.yml`. Keep the `./` prefix on additional resources so each path matches at the project root. Quarto can also copy files referenced by a page. Inspect the rendered directory when adding downloads, images or links.

For the first release, create an empty GitHub repository under the intended account. Leave the initialization options for a README, licence and gitignore unchecked. From the project directory, use PowerShell to render and review the files.

```powershell
quarto check
quarto render
Get-ChildItem -LiteralPath _site -Recurse -Force -File | Select-Object FullName
git status --short --branch
git add --dry-run -- .
```

When ready to make the first commit, choose the identity you want visible on GitHub. For a private email address, use the noreply address shown in your GitHub email settings as the commit email.

```powershell
git config --local user.name "Hugo Martínez Ibarra"
$commitEmail = Read-Host "Commit email to display on GitHub"
git config --local user.email "$commitEmail"
git add -- .
git diff --cached --name-status
```

After reviewing the staged names and the PDFs, commit the source and connect the empty repository. These commands assume the initial local branch is `master` and there is no `origin`.

```powershell
git commit -m "Prepare first public website release"
git branch -m main
$repositoryUrl = Read-Host "HTTPS or SSH URL of your empty GitHub repository"
git remote add origin "$repositoryUrl"
git remote -v
```

After confirming the destination and granting publication approval, push the source and publish the reviewed render. Authenticate with GitHub when prompted. If you edit anything after rendering, render and inspect the output again first.

```powershell
git push -u origin main
quarto publish gh-pages --no-render
```

Quarto creates the `gh-pages` branch. In **Settings → Pages**, verify **Deploy from a branch → gh-pages → / (root)**. Open the Pages URL displayed there and test a nested page and all three downloads. For subsequent releases, repeat the source and output review before pushing. [Quarto’s GitHub Pages guide](https://quarto.org/docs/publishing/github-pages.html)
