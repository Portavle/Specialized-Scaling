# Specialized-Scaling
Scales Pixel Art to a larger size inspired by the eagle3x scaling algorithm used in a game called 'wuppo'

Make 2 empty folders named 'data' and 'output' in the same folder as the SpecializedScaling program.
Running the program will take all pngs put into the 'data' folder and scale it using variables manually edited in the code and put it into the 'output' folder

Manual variables to edit

saveImg : when false, shows a preview of what the img looks like without saving it to the 'output' folder
growth : enlarges every pixel by this integer factor if selected in the 'type' catagory
threshold : number between 0 - 1. Allows the style to be applied to colors similar to each other. Closer to 0 is more strict.
type : the type of enlargement to happen

//types: 
//enlarge (enlarges the image by int growth factor. Great for pixel art)
//wuppo (mimiks the wuppo style [3x with custom interpolation])
//wuppo2 (mimiks the wuppo style but TWICE [9x with custom interpolation])
//wuppo3 (mimiks the wuppo style but THRICE [27x with custom interpolation])
//both1 (does wuppo style [3x], then enlarges by int growth factor)
//both2 (enlarges by int growth factor, then does wuppo style [3x] great to retain blockiness)
