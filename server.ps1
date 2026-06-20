$port = 8000
$dir = "C:\Users\wthazey\.gemini\antigravity\scratch\erl-christian-portfolio"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:$port/")
$listener.Prefixes.Add("http://localhost:$port/")
Write-Host "Preparing to start server at http://127.0.0.1:$port/"
try {
    $listener.Start()
    Write-Host "PowerShell Web Server started successfully. Listening on http://127.0.0.1:$port/"
    
    while ($listener.IsListening) {
        try {
            $context = $listener.GetContext()
            $request = $context.Request
            $response = $context.Response
            
            $urlPath = $request.Url.LocalPath
            Write-Host "Received request for: $urlPath"
            
            if ($urlPath -eq "/") {
                $urlPath = "/index.html"
            }
            
            # Sanitize path to prevent directory traversal
            $urlPath = $urlPath.Replace("..", "")
            $filePath = Join-Path $dir $urlPath
            
            if (Test-Path $filePath -PathType Leaf) {
                $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
                $contentType = switch ($ext) {
                    ".html" { "text/html; charset=utf-8" }
                    ".css"  { "text/css; charset=utf-8" }
                    ".js"   { "application/javascript; charset=utf-8" }
                    ".png"  { "image/png" }
                    ".jpg"  { "image/jpeg" }
                    ".jpeg" { "image/jpeg" }
                    ".svg"  { "image/svg+xml" }
                    default { "application/octet-stream" }
                }
                
                $response.ContentType = $contentType
                $fileStream = [System.IO.File]::OpenRead($filePath)
                try {
                    $fileStream.CopyTo($response.OutputStream)
                } finally {
                    $fileStream.Close()
                }
            } else {
                $response.StatusCode = 404
                [byte[]]$bytes = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found: $urlPath")
                $response.ContentType = "text/plain; charset=utf-8"
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            }
            $response.OutputStream.Close()
        } catch {
            Write-Host "Error processing request: $_"
            if ($response) {
                try { $response.Close() } catch {}
            }
        }
    }
} catch {
    Write-Error "Server initialization error: $_"
} finally {
    if ($listener) {
        $listener.Close()
    }
}
