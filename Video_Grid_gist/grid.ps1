<#
This script takes an non-prime number of videos with the same size and combines
Them into a grid using the ffmpeg xstack filter. It also combines their audios
with the amix filter. It also loops until the longest video ends
#>
param($video_height, $video_width)

function Get-Factor {
    param (
        [int]$i
    )
    write-host($i)
    for ($j = [int][Math]::sqrt($i); $j -gt 0; $j--) {
        if ($i % $j -eq 0){
            return $j
        }
    }
    return 1
}

$vids = [System.Collections.ArrayList]::new()
$i = 0;
Get-ChildItem -Path $PWD | ForEach-Object {
    $i+=1;
    [void]$vids.Add($_.FullName)
}

$rows = Get-Factor -i $i
$cols = $i / $rows
if ($rows -eq 1) {
    $except =  "$i number of vids won't make a grid"
    throw $except
} else {
    write-host ("yay! good num")
}

$big_tuple = @("", 0)
foreach($vid in $vids) {
    $duration = ffprobe  -i $vid -v error -select_streams v:0 -show_entries format=duration -of csv=p=0
    $tuple = @($vid, [double]$duration)
    if ($tuple[1] -gt $big_tuple[1]) {
        $big_tuple = $tuple
    }
}

$cmd = "ffmpeg"
foreach($vid in $vids) {
    if ($vid -ne $big_tuple[0]) {
        $cmd += " -stream_loop -1"
    }
    $cmd += " -i `"$vid`"" 
}


$cmd += " -filter_complex `""
# [0:v] setpts=PTS-STARTPTS, scale=qvga [a0]; \
for($z = 0; $z -lt $vids.Count; $z++) {
    $cmd += " [$($z):v] setpts=PTS-STARTPTS, scale=in_w/2:in_h/2 [a$z];"
}
# [a0][a1][a2][a3][a4][a5][a6][a7][a8]xstack=inputs=9:layout=0_0|w0_0|w0+w1_0|0_h0|w0_h0|w0+w1_h0|0_h0+h1|w0_h0+h1|w0+w1_h0+h1[out] \
for($z = 0; $z -lt $vids.Count; $z++) {
    $cmd += "[a$($z)]"
}

$cmd += "xstack=inputs=$($vids.Count):layout="

$width = $video_height/2
$height = $video_width/2
for($row = 0; $row -lt $rows; $row++) {
    for ($col = 0; $col -lt $cols; $col++) {
        $cmd += "$($row*$width)_$($col*$height)|"
    }
}
$cmd += "[vout];"
$cmd += "amix=inputs=$($vids.Count)`""
# $cmd += "amix=inputs=$($vids.Count):duration=longest:normalize=1[aout]`""
$cmd += " -map `"[vout]`" -t $($big_tuple[1]) -c:v libx264 -c:a aac grid.mp4"

invoke-expression $cmd