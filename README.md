# heic2jpg
Pain-free heif-converter decorator to converting iPhone photos from HEIC to jpg with saving metadata and date of photo creating


#TODO move in Docker
deps (ubuntu25):
```
sudo apt install libheif-examples
sudo apt-get install libimage-exiftool-perl 
```


use:

```
./convert.sh PATH/TO/PHOTOS/
```

if need to generate .exif and .xmp files:

```
./convert.sh PATH/TO/PHOTOS/ -a
```