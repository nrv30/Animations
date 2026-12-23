param($file_name)

$command = "ffmpeg -framerate 30 -start_number 1 -i frame-%d.bmp $($file_name)"
invoke-expression($command)
