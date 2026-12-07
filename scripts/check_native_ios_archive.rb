#!/usr/bin/env ruby
require 'base64'

required = %w[XOR_KEY REMOTE_CONFIG_PUBLIC_KEY FASTCAT_KEY_CURRENT_ID FASTCAT_KEY_CURRENT
              FASTCAT_KEY_NEXT_ID FASTCAT_KEY_NEXT FASTCAT_SUBSCRIPTION_FLAG]
invalid = required.select { |field| ENV[field].to_s.strip.empty? }
%w[REMOTE_CONFIG_PUBLIC_KEY FASTCAT_KEY_CURRENT FASTCAT_KEY_NEXT].each do |field|
  begin
    invalid << field unless Base64.strict_decode64(ENV[field].to_s.strip).bytesize == 32
  rescue ArgumentError
    invalid << field
  end
end
if ENV['FASTCAT_KEY_CURRENT_ID'] == ENV['FASTCAT_KEY_NEXT_ID']
  invalid << 'FASTCAT_KEY_NEXT_ID'
end
unless invalid.empty?
  abort "error: Check these fields in ios/Native/Config.xcconfig: #{invalid.uniq.join(', ')}"
end
