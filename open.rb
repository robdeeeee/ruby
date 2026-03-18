#!/usr/bin/env ruby

require 'socket'
require 'resolv'
require 'timeout'

TARGET = ARGV[0] || "example.com"
PORTS = [21, 22, 25, 53, 80, 110, 139, 143, 443, 445, 3389]

puts "[*] Target: #{TARGET}"

# Resolve DNS
begin
  ip = Resolv.getaddress(TARGET)
  puts "[+] Resolved IP: #{ip}"
rescue
  puts "[-] Could not resolve target"
  exit
end

# Port scanning
def scan_port(ip, port)
  begin
    Timeout.timeout(1) do
      socket = TCPSocket.new(ip, port)
      banner = socket.recv(1024).strip rescue ""
      socket.close

      return banner.empty? ? "open" : "open (#{banner})"
    end
  rescue
    return nil
  end
end

puts "\n[*] Scanning ports..."

PORTS.each do |port|
  result = scan_port(ip, port)
  if result
    puts "[OPEN] Port #{port}: #{result}"
  end
end

puts "\n[*] Scan complete."
