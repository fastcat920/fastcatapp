#!/usr/bin/env ruby
require 'base64'

Dir.chdir(File.expand_path('..', __dir__))
source = 'ios/Flutter/ReleaseSecrets.xcconfig'
destination = 'ios/Native/Config.xcconfig'
abort "Missing #{source}" unless File.file?(source)
abort "#{destination} already exists" if File.exist?(destination)

assignment = File.foreach(source).filter_map do |line|
  line.match(/^\s*DART_DEFINES\s*=\s*(.*?)\s*$/)&.captures&.first
end.last
abort 'Missing DART_DEFINES in the Flutter Release settings' unless assignment
begin
  values = assignment.split(',').to_h { |entry| Base64.strict_decode64(entry.strip).split('=', 2) }
rescue ArgumentError
  abort 'Invalid DART_DEFINES in the Flutter Release settings'
end

required = %w[XOR_KEY REMOTE_CONFIG_PUBLIC_KEY FASTCAT_KEY_CURRENT_ID FASTCAT_KEY_CURRENT
              FASTCAT_KEY_NEXT_ID FASTCAT_KEY_NEXT]
optional = %w[FASTCAT_SUBSCRIPTION_FLAG FASTCAT_REQUIRE_ENCRYPTION]
required.each do |key|
  abort "Missing or invalid #{key}" unless values[key]&.match?(/\A[A-Za-z0-9_=+\/.:-]+\z/) &&
                                             !values[key].include?('//')
end
%w[REMOTE_CONFIG_PUBLIC_KEY FASTCAT_KEY_CURRENT FASTCAT_KEY_NEXT].each do |key|
  begin
    abort "Invalid #{key}" unless Base64.strict_decode64(values[key]).bytesize == 32
  rescue ArgumentError
    abort "Invalid #{key}"
  end
end
abort 'Subscription key IDs must differ' if values['FASTCAT_KEY_CURRENT_ID'] == values['FASTCAT_KEY_NEXT_ID']

File.open(destination, File::WRONLY | File::CREAT | File::EXCL, 0o600) do |file|
  (required + optional).each do |key|
    value = values[key]
    next unless value&.match?(/\A[A-Za-z0-9_.:-]+\z/) || required.include?(key)
    file.puts "#{key} = #{value}"
  end
end
puts "Imported local build parameters into #{destination}"
