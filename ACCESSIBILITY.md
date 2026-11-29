# Accessibility

## Our commitment

Civic aims to provide a usable experience for people with different disabilities, devices, and assistive technologies. Accessibility issues are bugs, and reports and contributions are welcome. This statement is a project goal, not a claim that the theme or any site using it conforms to a particular standard or law.

## Design and supported environments

Civic targets current desktop and mobile browsers. Its templates use HTML landmarks, headings, a skip link, and native navigation controls. Layouts are responsive, colors follow the system light or dark preference, and essential content and navigation work without JavaScript. The optional appearance selector requires JavaScript.

The project has checked representative desktop and mobile layouts and selected text, link, and control color pairs in the built-in palettes. Comprehensive testing across browsers, screen readers, input devices, and operating systems has not yet been completed; compatibility with every combination is not guaranteed. The automated Hugo smoke test checks builds and content behavior, not accessibility conformance.

## Known limitations and site-owner responsibilities

- Browser reader modes are controlled by the browser and may not be available on every page or preserve interactive content.
- Custom colors, site content, images, PDFs, external links, and third-party services need their own accessibility review. A theme cannot make inaccessible documents or vendor services accessible automatically.
- Site owners should test keyboard navigation, focus visibility, zoom and reflow, color contrast, screen readers, and their content and services. Avoid claiming compliance without an appropriate assessment.

## Report a barrier

Open an [accessibility issue](https://github.com/Massiv3Troll/adahlen-civic/issues/new?template=03-accessibility.md) describing the page or feature, the barrier, and steps to reproduce. If comfortable, include the browser, device or operating system, assistive technology and version, and a screenshot or example. Do not include private information. For sensitive details, request a private contact channel without posting those details publicly. See [Contributing](CONTRIBUTING.md) for the development workflow.