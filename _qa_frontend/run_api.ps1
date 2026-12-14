$php = 'C:\laragon\bin\php\php-8.4.1-Win32-vs17-x64\php.exe'
$router = 'C:\flutter\campus service\campus_service_api\vendor\laravel\framework\src\Illuminate\Foundation\resources\server.php'
$cwd = 'C:\flutter\campus service\campus_service_api\public'

foreach ($p in 8001..8006) {
  Start-Process -FilePath $php -ArgumentList "-S 127.0.0.1:$p `"$router`"" -WorkingDirectory $cwd -WindowStyle Hidden
}
Start-Sleep -Seconds 3
Write-Output 'PHP workers up on 8001-8006. Starting proxy...'
node 'C:\flutter\campus service\_qa_frontend\api_proxy.js'
