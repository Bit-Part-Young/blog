# frozen_string_literal: true

# kramdown-parser-gfm (1.1.0, latest) marks list items as to-dos with a sticky flag: once one item
# in a list starts with `[ ]` / `[x]`, every item after it gets class="task-list-item" too, and the
# theme hides the bullet of those. In
#
#   - [ ] a question
#   - [a link](...)        <- shown without a bullet
#
# the second line loses its bullet, unlike in Obsidian. Keep the class only on items that really
# start with a checkbox.

require "kramdown-parser-gfm"

module GfmTaskListFix
  CHECKBOX = '<input type="checkbox" class="task-list-item-checkbox"'

  def parse_list
    result = super
    list = @tree.children.select { |el| Kramdown::Parser::GFM::LIST_TYPES.include?(el.type) }.last
    list&.children&.each do |li|
      next unless li.attr["class"] == "task-list-item"

      first = li.children.first
      text = first&.type == :p ? first.children.first : nil
      next if %i[raw_text text].include?(text&.type) && text.value.start_with?(CHECKBOX)

      li.attr.delete("class")
    end
    result
  end
end

Kramdown::Parser::GFM.prepend(GfmTaskListFix)
