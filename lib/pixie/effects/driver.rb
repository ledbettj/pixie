module Pixie
  module Effects
    class Driver
      attr_reader :stack, :pixels

      def initialize(pixels)
        @pixels = pixels
        @stack  = []
      end

      def append(effect_klass, **kwargs)
        stack.push(effect_klass.new(**kwargs))
        self
      end

      # Run the effects until end_time, or forever when it is nil.
      def run(end_time = nil)
        while (t = Time.now) && (end_time.nil? || t < end_time)
          stack
            .select { |effect| effect.update?(t) }
            .each   { |effect| effect.update(pixels); effect.post_update(t) }

          stack.each { |effect| effect.render(pixels) }
          pixels.render

          to_sleep = stack.map { |effect| effect.sleep_after(t) }&.min || 1.0

          sleep(to_sleep)
        end
      end
    end
  end
end
