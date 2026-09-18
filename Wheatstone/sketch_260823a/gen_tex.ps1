# generate dvi's
Get-ChildItem | 
    ForEach-Object {
        if ($_.extension -eq '.tex') {
            latex $_.Name --output-directory=dvis
        }
    }

# generate pngs
cd images
Get-ChildItem "../dvis" | 
    ForEach-Object {
        if ($_.extension -eq '.dvi') {
            dvipng $_.FullName -D 600 -T tight -bg Transparent
        }
    }