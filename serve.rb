require 'socket'

ROOT = '/Users/openclaw/TapNPuff'
PORT = 4755

server = TCPServer.new('127.0.0.1', PORT)
$stdout.sync = true
puts "Serving #{ROOT} on http://127.0.0.1:#{PORT}"

MIME = {
  '.html' => 'text/html; charset=utf-8',
  '.css'  => 'text/css; charset=utf-8',
  '.js'   => 'application/javascript; charset=utf-8',
  '.png'  => 'image/png',
  '.jpg'  => 'image/jpeg',
  '.jpeg' => 'image/jpeg',
  '.svg'  => 'image/svg+xml',
  '.ico'  => 'image/x-icon',
}

loop do
  begin
    client = server.accept
    request_line = client.gets
    next if request_line.nil?
    method, path, _ = request_line.split(' ')

    # consume headers
    while (line = client.gets) && line != "\r\n"; end

    path = '/index.html' if path == '/' || path.nil?
    path = path.split('?').first
    full = File.join(ROOT, path)

    if File.file?(full)
      data = File.binread(full)
      ext = File.extname(full).downcase
      ctype = MIME[ext] || 'application/octet-stream'
      client.write "HTTP/1.1 200 OK\r\nContent-Type: #{ctype}\r\nContent-Length: #{data.bytesize}\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n"
      client.write data
    else
      body = "404 Not Found: #{path}"
      client.write "HTTP/1.1 404 Not Found\r\nContent-Type: text/plain\r\nContent-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}"
    end
  rescue => e
    begin
      msg = "500 #{e.class}: #{e.message}"
      client.write "HTTP/1.1 500 Server Error\r\nContent-Type: text/plain\r\nContent-Length: #{msg.bytesize}\r\nConnection: close\r\n\r\n#{msg}" if client
    rescue; end
  ensure
    client.close rescue nil
  end
end
