# frozen_string_literal: true

require 'nokogiri'

module RTF
  module Converters
    class HTML
      def initialize(html)
        raise TypeError, "HTML must be a String, not #{html.class}" unless html.is_a?(String)

        # Bytes that are not valid in the encoding of the string become
        # U+FFFD, as with Tidy, instead of failing halfway through.
        @html = Nokogiri::HTML::Document.parse(html.scrub)

        # After an error such as elements nested more than 255 levels deep,
        # libxml2 leaves the rest of the HTML out of the document.
        error = @html.errors.find(&:fatal?)
        RTFError.fire("Unable to parse the HTML: #{error}") if error
      end

      def to_rtf(options = {})
        to_rtf_document(options).to_rtf
      end

      def to_rtf_document(options = {})
        font  = Helpers.font(options[:font] || :default)
        nodes = NodeSet.new @html.css('body').children

        RTF::Document.new(font).tap do |rtf|
          nodes.to_rtf(rtf)
        end
      end

      module Helpers
        module_function

        def font(key)
          RTF::Font.new(*case key
                         when :default   then [RTF::Font::ROMAN,  'Times New Roman']
                         when :monospace then [RTF::Font::MODERN, 'Courier New']
                         else raise ArgumentError, "Unknown font: #{key.inspect}"
                         end)
        end

        def style(key)
          RTF::CharacterStyle.new.tap do |style|
            case key.to_sym
            when :h1
              style.font_size = 44
              style.bold = true
            when :h2
              style.font_size = 36
              style.bold = true
            when :h3
              style.font_size = 28
              style.bold = true
            when :h4
              style.font_size = 22
              style.bold = true
            end
          end
        end
      end

      class NodeSet
        def initialize(nodeset)
          @nodeset = nodeset
        end

        def to_rtf(rtf)
          @nodeset.each do |node|
            Node.new(node).to_rtf(rtf)
          end
        end
      end

      class Node # :nodoc:
        # Elements rendered as their own line, so whitespace next to them is
        # not shown, and the body, where the text starts and ends. Every other
        # element is rendered inside the surrounding text.
        BLOCKS = %w[blockquote body br center dir div h1 h2 h3 h4 li menu ol p ul].freeze

        # Blocks left out when they hold only whitespace, as Tidy did, so that
        # they add no empty line. An empty item still shows its bullet.
        DROPPED_WHEN_EMPTY = (BLOCKS - %w[body br li]).freeze

        def initialize(node)
          @node = node
        end

        def to_rtf(rtf)
          render(rtf) unless DROPPED_WHEN_EMPTY.include?(@node.name) && @node.children.all?(&:blank?)
          rtf
        end

        def recurse
          ->(rtf) { NodeSet.new(@node.children).to_rtf(rtf) }
        end

        private

        def render(rtf)
          case @node.name
          when 'text'                   then rtf << text
          when 'br'                     then rtf.line_break
          when 'b', 'strong'            then rtf.bold(&recurse)
          when 'i', 'em', 'cite'        then rtf.italic(&recurse)
          when 'u'                      then rtf.underline(&recurse)
          when 'del', 's', 'strike'     then rtf.strike(&recurse)
          when 'blockquote', 'p', 'div', 'center' then paragraph(rtf)
          when 'sup'                    then rtf.superscript(&recurse)
          when 'sub'                    then rtf.subscript(&recurse)
          when 'ul', 'dir', 'menu'      then list(rtf, :bullets)
          when 'ol'                     then list(rtf, :decimal)
          when 'li'                     then item(rtf)
          when 'a'                      then rtf.link @node[:href], &recurse
          when 'h1', 'h2', 'h3', 'h4'   then rtf.apply(Helpers.style(@node.name), &recurse)
                                             rtf.line_break
          when 'code'                   then rtf.font Helpers.font(:monospace), &recurse
          # Such as span, font or td. Only text nodes are rendered, so the
          # CDATA that libxml2 makes of scripts and styles is left out.
          else recurse.call(rtf)
          end
        end

        # RTF lists have nine levels: the lists nested deeper stay at the ninth.
        def list(rtf, kind)
          return recurse.call(rtf) if rtf.is_a?(ListLevelNode) && rtf.level == ListLevel::ValidLevels.max

          rtf.list(kind, &recurse)
        end

        # As Tidy did, an item outside a list gets a bulleted list of its own.
        def item(rtf)
          return rtf.item(&recurse) if rtf.is_a?(ListLevelNode)

          rtf.list(:bullets) { |list| list.item(&recurse) }
        end

        # As Tidy did, render a div that only wraps another div as that div,
        # so that it adds no empty paragraph.
        def paragraph(rtf)
          content = @node.children.reject(&:blank?)
          return recurse.call(rtf) if @node.name == 'div' && content.map(&:name) == ['div']

          rtf.paragraph(&recurse)
        end

        # As in a browser, each run of whitespace becomes a space, but \s
        # leaves out non-breaking spaces. Spaces are kept between inline
        # content but dropped where the text starts or ends a block.
        def text
          text = @node.text.gsub(/\s+/, ' ')
          text = text.lstrip if block_edge?(@node, :previous_sibling)
          text = text.rstrip if block_edge?(@node, :next_sibling)
          text
        end

        def block_edge?(node, direction)
          sibling = node.public_send(direction)
          return BLOCKS.include?(sibling.name) if sibling

          BLOCKS.include?(node.parent.name) || block_edge?(node.parent, direction)
        end
      end
    end
  end
end
