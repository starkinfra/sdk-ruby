require_relative('../utils/rest')

module StarkInfra
  class CreditNote
    # # CreditNote::TemplateReplacements object
    #
    # The CreditNote::TemplateReplacements object carries the values that fill the placeholders of the
    # contract template of a CreditNote. Its attributes are free: they depend on the template.
    #
    # ## Parameters (optional):
    # - **kwargs [string]: placeholder name and its value. A name in snake_case is sent in camelCase
    # (ex: guarantor_name: 'Jon Snow' is sent as guarantorName) and a name in camelCase is sent as written
    # (ex: 'guarantorName' => 'Jon Snow'). A name that cannot be sent exactly (ex: 'CPF', 'taxID', which the core would
    # rewrite) or two names that reach the same placeholder raise ArgumentError when the request is built, so a
    # placeholder is never sent altered, even when its value is nil. Values that are nil are not sent.
    class TemplateReplacements < StarkCore::Utils::SubResource
      def initialize(**kwargs)
        @entries = {}
        kwargs.each { |key, value| @entries[key.to_s] = value }
        @core_names = core_names_by_entry(@entries.keys)
        @unsendable = unsendable_entries(@core_names)
      end

      # # Read a value
      #
      # ## Parameters (required):
      # - key [string or symbol]: placeholder name exactly as it was given to the object or returned by the API.
      #   The name is not converted to camelCase here, that only happens when the request is sent. ex: 'guarantorName'
      #
      # ## Return:
      # - value of the placeholder, or nil when it is absent
      def [](key)
        @entries[key.to_s]
      end

      # # Hash with every placeholder
      #
      # ## Return:
      # - Hash with the placeholder names as string keys, exactly as given or returned (no camelCase conversion, nil values kept)
      def to_h
        @entries.dup
      end

      # The core serializes an entity by walking instance_variables/instance_variable_get and then rewrites every name with
      # snake_to_camel, which lowercases all but the first letter of each word ("taxIdAvalista" would become
      # "taxidavalista"). Exposing the entries through them lets any placeholder name travel, including names that are
      # not valid Ruby identifiers (ex: "guarantor-name"), and handing the core the snake_case form of a camelCase name
      # makes it send the name exactly as written.
      def instance_variables
        @core_names.values.map { |name| :"@#{name}" }
      end

      def instance_variable_get(name)
        key = @core_names.key(name.to_s[1..])
        raise ArgumentError, unsendable_message(key) if @unsendable.include?(key)

        @entries[key]
      end

      # The inherited to_s walks instance_variables/instance_variable_get, which now speak the names handed to the core
      # and raise for a name that cannot be sent. Printing must work for any object, including one read from the API, so
      # it shows the entries as they were given or received.
      def to_s
        fields = @entries.map { |key, value| "#{key}: #{value.to_s.lines.map(&:chomp).join("\n  ")}" }.join(",\n  ")
        "#{class_name}(\n  #{fields}\n)"
      end

      # pp reads the names from instance_variables but the values through instance_eval, which would show nil (or raise
      # for names that are not valid Ruby identifiers), so it prints the entries directly.
      def pretty_print(printer)
        printer.group(1, "#<#{self.class.name}", '>') do
          printer.breakable
          printer.pp(@entries)
        end
      end

      # # Parse CreditNote::TemplateReplacements
      #
      # Converts a hash received from the API (or given by the user) into a CreditNote::TemplateReplacements object.
      #
      # ## Parameters (required):
      # - template_replacements [hash or CreditNote::TemplateReplacements object, nil]: value to be parsed.
      #
      # ## Return:
      # - parsed CreditNote::TemplateReplacements object, or nil
      def self.parse_template_replacements(template_replacements)
        return template_replacements if template_replacements.nil?
        return template_replacements if template_replacements.is_a? TemplateReplacements
        return new(**template_replacements) if template_replacements.is_a? Hash

        raise "template_replacements must be a Hash or a CreditNote::TemplateReplacements, but not a #{template_replacements.class}"
      end

      private

      # Name handed to the core for each entry. A name with an uppercase letter is camelCase: it is handed over as
      # snake_case, which the core turns back into the same name. A name without one goes as it is (snake_case or any
      # other form), as before.
      def core_names_by_entry(keys)
        keys.each_with_object({}) do |key, names|
          names[key] = key.match?(/[[:upper:]]/) ? StarkCore::Utils::Case.camel_to_snake(key) : key
        end
      end

      # Entries the request cannot carry exactly: a camelCase name the core would rewrite, and every name of a group
      # that reaches the same placeholder.
      def unsendable_entries(core_names)
        sent_as = core_names.transform_values { |name| name.empty? ? name : StarkCore::Utils::Case.snake_to_camel(name) }
        altered = core_names.keys.select { |key| key.match?(/[[:upper:]]/) && sent_as[key] != key }
        shared = sent_as.group_by { |_key, wire| wire }.values.select { |group| group.size > 1 }.flatten(1).map(&:first)
        altered | shared | core_names.keys.select(&:empty?)
      end

      def unsendable_message(_key)
        names = @unsendable.map(&:inspect).join(', ')
        "template replacement names cannot be sent exactly: #{names}. The core rewrites a camelCase name it cannot " \
          'reproduce (ex: CPF, taxID) and two names that reach the same placeholder collide'
      end
    end
  end
end
