require 'cgi'

# Demo mode – chapter title cards and element highlighting for screen
# recording / screen-sharing. Mirrors the playwright-bdd-suite `demo.ts`
# helpers. Every method no-ops unless DEMO=true, so normal test runs are
# unaffected.
module Demo
  STYLES = {
    action: { outline: '3px solid #e63946', shadow: '0 0 0 6px rgba(230,57,70,.3)' },
    verify: { outline: '3px solid #2a9d8f', shadow: '0 0 0 6px rgba(42,157,143,.3)' }
  }.freeze

  module_function

  def enabled?
    ENV['DEMO'] == 'true'
  end

  def show_chapter_title(scenario)
    return unless enabled?

    feature_name = read_feature_name(scenario.location.file)
    fields = read_example_fields(scenario.location.file, scenario.location.line)
                .map { |k, v| [CGI.escapeHTML(k), CGI.escapeHTML(v)] }

    page.execute_script(<<~JS, CGI.escapeHTML(feature_name), CGI.escapeHTML(scenario.name), fields)
      const el = document.createElement('div');
      el.id = '__demo-chapter';
      el.style.cssText = [
        'position:fixed;top:0;left:0;width:100%;height:100%;',
        'background:#1a1a2e;color:#eee;z-index:2147483647;',
        'display:flex;flex-direction:column;align-items:center;justify-content:center;',
        'font-family:system-ui,sans-serif;text-align:center;padding:2rem;box-sizing:border-box;',
      ].join('');

      const fields = arguments[2];
      const fieldsHtml = fields.length
        ? '<div style="margin-top:2rem;text-align:left;font-family:Consolas,monospace;' +
          'font-size:1rem;border-left:3px solid rgba(255,255,255,.25);padding-left:1rem;">' +
          fields.map(([k, v]) => `<div>${k} = "${v}"</div>`).join('') +
          '</div>'
        : '';

      el.innerHTML = `
        <p style="font-size:1rem;opacity:.6;margin:0 0 .4rem;text-transform:uppercase;letter-spacing:.12em">Feature</p>
        <h1 style="font-size:2rem;margin:0 0 2.5rem;font-weight:600">${arguments[0]}</h1>
        <p style="font-size:1rem;opacity:.6;margin:0 0 .4rem;text-transform:uppercase;letter-spacing:.12em">Scenario</p>
        <h2 style="font-size:1.4rem;margin:0;font-weight:400;opacity:.9">${arguments[1]}</h2>
        ${fieldsHtml}
      `;
      document.body.appendChild(el);
    JS

    sleep 2

    page.execute_script("document.getElementById('__demo-chapter')?.remove();")
  end

  def highlight(element, type: :action, duration: 0.6)
    return unless enabled?

    style = STYLES.fetch(type)
    page.execute_script(
      "arguments[0].style.outline = arguments[1]; arguments[0].style.boxShadow = arguments[2];",
      element, style[:outline], style[:shadow]
    )

    sleep duration

    page.execute_script(
      "arguments[0].style.outline = ''; arguments[0].style.boxShadow = '';",
      element
    )
  end

  # -- Feature-file parsing for the chapter title -----------------------------

  def read_feature_name(file)
    line = File.readlines(file).find { |l| l.strip.start_with?('Feature:') }
    line ? line.strip.sub(/^Feature:\s*/, '') : ''
  end

  # Scenario Outline example rows: Cucumber's scenario.location.line points at
  # the specific Examples row backing this run, so we walk upward from there
  # to the table header and zip the two rows together. Plain Scenarios (no
  # Examples table) simply have a non-table line at that location, so this
  # returns [].
  def read_example_fields(file, line)
    lines = File.readlines(file)
    row_line = lines[line - 1]
    return [] unless row_line && row_line.strip.start_with?('|')

    header_index = example_header_index(lines, line)
    parse_table_row(lines[header_index]).zip(parse_table_row(row_line))
  end

  # 1-based position of this row within its Examples table (excluding the
  # header), e.g. 3 for the third data row - nil for plain Scenarios. Used to
  # disambiguate per-row video filenames (Example1, Example2, ...).
  def example_row_number(file, line)
    lines = File.readlines(file)
    row_line = lines[line - 1]
    return nil unless row_line && row_line.strip.start_with?('|')

    (line - 1) - example_header_index(lines, line)
  end

  # Walks upward from a table row to the index of its header row (the
  # topmost line in the contiguous block of `|`-prefixed lines).
  def example_header_index(lines, line)
    header_index = line - 1
    header_index -= 1 while header_index > 0 && lines[header_index - 1].strip.start_with?('|')
    header_index
  end

  # Splits a Gherkin data-table row on unescaped `|`, resolving the table
  # escape sequences (`\|`, `\\`, `\n`) left-to-right as the Gherkin spec
  # requires - a naive `split('|')` would break on cells like
  # contact.feature's `^(?:Please )?[Ff]ill (?:in\|out) this field\.?$`.
  def parse_table_row(line)
    cells = []
    current = +''
    chars = line.strip.chars
    i = 0
    while i < chars.length
      ch = chars[i]
      if ch == '\\' && ['\\', '|', 'n'].include?(chars[i + 1])
        current << (chars[i + 1] == 'n' ? "\n" : chars[i + 1])
        i += 2
        next
      end

      if ch == '|'
        cells << current.strip
        current = +''
      else
        current << ch
      end
      i += 1
    end
    cells.shift if cells.first == ''
    cells
  end
end

World(Demo)
