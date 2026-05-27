# frozen_string_literal: true

require "dry/monads"
require "initable"
require "liquid"

module Terminus
  module Aspects
    module Extensions
      module Importers
        module Remote
          module Transformers
            # A Liquid template formatter.
            class Retemplate
              include Initable[parser: Liquid::Template]
              include Dry::Monads[:result]

              def call template, buffer
                template = parser.parse template
                visit template.root, buffer
              end

              private

              # :reek:FeatureEnvy
              # :reek:DuplicateMethodCall
              # :reek:TooManyStatements
              def visit node, buffer
                case node
                  when String then buffer << node
                  when Liquid::Document, Liquid::Block, Liquid::BlockBody
                    node.nodelist.each { visit it, buffer }
                  when Liquid::Assign then buffer << "{% #{node.to} = #{assignment node.from} %}"
                  when Liquid::Tag then buffer << node.raw
                  when Liquid::Variable then buffer << "{{ #{node.raw.strip} }}"
                  else Falure "Unknown node: #{node.inspect}."
                end
              end

              # :reek:UtilityFunction
              def assignment node
                case node
                  when Liquid::Variable then node.raw
                  else node
                end
              end
            end
          end
        end
      end
    end
  end
end
