PImage imgInit;
PImage imgProc;

File dir;
File[] files;

//do you want to save the img?
boolean saveImg = true;
// By how much do you want to enlarge? (Not counting wuppo type)
int growth = 2;
// By how much are similar colors calculated (0 - 1). Great on images with grain.
float threshold = 0.03;
//types: 
//enlarge (enlarges the image by int growth factor. Great for pixel art)
//wuppo (mimiks the wuppo style [3x with custom interpolation])
//wuppo2 (mimiks the wuppo style but TWICE [9x with custom interpolation])
//wuppo3 (mimiks the wuppo style but THRICE [27x with custom interpolation])
//both1 (does wuppo style [3x], then enlarges by int growth factor)
//both2 (enlarges by int growth factor, then does wuppo style [3x] great to retain blockiness)
String type = "wuppo";

//Here is where the magic happens. After inserting the image in the data folder,
//You can either:
//do an individual Image by setting ingImg to true and Write the file name and type or
//set indImg to false to output all files
boolean indImg = false;
String fileNameToChange = "DR2CSmall";
String fileTypeToChange = ".png";

void setup() 
{
  size(32,32);
  
  dir = new File(sketchPath("data"));
  files = dir.listFiles();
  String[] fileNames = dir.list();
  
  if(indImg) 
  {
    String file = fileNameToChange + fileTypeToChange;
    imgInit = loadImage(file);
    
    loadPixels();
    imgInit.loadPixels();
    
    processImg();
    
    imgProc.updatePixels();
    if(saveImg) {
      customSave(imgProc, fileNameToChange, fileTypeToChange);
    }
  }
  if(!indImg) 
  {
    for(int fileIndex = 0; fileIndex<files.length; fileIndex++) {
      String file = files[fileIndex].getAbsolutePath();
      if(!file.toLowerCase().endsWith(".png")) 
      {
        println(file + " is not a valid type. skipping...");
        continue;
      }
      imgInit = loadImage(file);
      
      loadPixels();
      imgInit.loadPixels();
      //imgProc.loadPixels();
      processImg();
      
      imgProc.updatePixels();
      if(saveImg) {
        customSave(imgProc, fileNames[fileIndex].substring(0, fileNames[fileIndex].indexOf(".")), ".png");
      }
    }
  }
  windowResize(imgProc.width,imgProc.height);
  
  //imgProc = createImage(imgInit.width*growth, imgInit.height*growth, ARGB);
}

void draw() 
{
  image(imgProc, 0, 0);
}

void processImg() {
  switch(type) 
  {
    case "enlarge":
     imgProc = enlarge(imgInit, growth);
     break;
    case "wuppo":
     imgProc = wuppo(imgInit);
     break;
    case "wuppo2":
     imgProc = wuppo(imgInit);
     imgProc = wuppo(imgProc);
     break;
    case "wuppo3":
     imgProc = wuppo(imgInit);
     imgProc = wuppo(imgProc);
     imgProc = wuppo(imgProc);
     break;
    case "both1":
     imgProc = wuppo(imgInit);
     imgProc = enlarge(imgProc, growth);
     break;
   case "both2":
     imgProc = enlarge(imgInit, growth);
     imgProc = wuppo(imgProc);
     break;
  }
}

PImage wuppo(PImage img) 
{  
  PImage outimg = createImage(img.width*3, img.height*3, ARGB);
  outimg.loadPixels();
  for(int x = 0; x < img.width; x++){
    for(int y = 0; y < img.height; y++){
      int loc = x+y*img.width;
      
      color topLeftP = img.pixels[loc];
      color topP = img.pixels[loc];
      color topRightP = img.pixels[loc];
      color leftP = img.pixels[loc];
      color sameP = img.pixels[loc];
      color rightP = img.pixels[loc];
      color bottomLeftP = img.pixels[loc];
      color bottomP = img.pixels[loc];
      color bottomRightP = img.pixels[loc];
      if(y != 0)
      {
        if(x != 0){topLeftP = img.pixels[loc-1-img.width];}
        topP = img.pixels[loc-img.width];
        if(x != img.width-1){topRightP = img.pixels[loc+1-img.width];}
      }
      if(x != 0){leftP = img.pixels[loc-1];}
      if(x != img.width-1){rightP = img.pixels[loc+1];}
      if(y != img.height-1)
      {
        if(x != 0){bottomLeftP = img.pixels[loc-1+img.width];}
        bottomP = img.pixels[loc+img.width];
        if(x != img.width-1){bottomRightP = img.pixels[loc+1+img.width];}
      }
      
      //mid pixel
      for(int i = 0; i < 3; i++) {
        for(int j = 0; j < 3; j++) {
          if(i == 1 || j == 1)
            outimg.set(x*3+i, y*3+j, sameP);
        }
      }
      //top left
      if(y == 0 || x == 0) {
        outimg.set(x*3, y*3, sameP); // fill screen edge
      } else if(similarTo(leftP, sameP, threshold) || similarTo(topP, sameP, threshold)) {
        outimg.set(x*3, y*3, sameP); //fill edge same
      } else if(similarTo(topLeftP, sameP, threshold)){
        outimg.set(x*3, y*3, sameP); //fill corner same
      } else if(similarTo(leftP, topP, threshold)) {
        outimg.set(x*3, y*3, leftP); //fill corner not same
      } else if(similarTo(leftP, topLeftP, threshold)) {
        outimg.set(x*3, y*3, brightest(topP, sameP)); //edge on left. Color brightest
      } else if(similarTo(topP, topLeftP, threshold)) {
        outimg.set(x*3, y*3, brightest(leftP, sameP)); //edge on top. Color brightest
      } else {
        outimg.set(x*3, y*3, sameP); //All different colors. fill same
      }
      //top right
      if(y == 0 || x == img.width-1) {
        outimg.set(x*3+2, y*3, sameP); // fill edge
      } else if(similarTo(rightP, sameP, threshold) || similarTo(topP, sameP, threshold)) {
        outimg.set(x*3+2, y*3, sameP); //fill edge same
      } else if(similarTo(topRightP, sameP, threshold)){
        outimg.set(x*3+2, y*3, sameP); //fill corner same
      } else if(similarTo(rightP, topP, threshold)){
        outimg.set(x*3+2, y*3, rightP); //fill corner not same
      } else if(similarTo(rightP, topRightP, threshold)) {
        outimg.set(x*3+2, y*3, brightest(topP, sameP)); //edge on right. Color brightest
      } else if(similarTo(topP, topRightP, threshold)) {
        outimg.set(x*3+2, y*3, brightest(rightP, sameP)); //edge on top. Color brightest
      } else {
        outimg.set(x*3+2, y*3, sameP); //All different colors. fill same
      }
      //bottom left
      if(y == img.height-1 || x == 0) {
        outimg.set(x*3, y*3+2, sameP); // fill edge
      } else if(similarTo(leftP, sameP, threshold) || similarTo(bottomP, sameP, threshold)) {
        outimg.set(x*3, y*3+2, sameP); //fill edge same
      } else if(similarTo(bottomLeftP, sameP, threshold)) {
        outimg.set(x*3, y*3+2, sameP); //fill corner same
      } else if(similarTo(leftP, bottomP, threshold)){
        outimg.set(x*3, y*3+2, leftP); //fill corner not same
      } else if(similarTo(leftP, bottomLeftP, threshold)) {
        outimg.set(x*3, y*3+2, brightest(bottomP, sameP)); //edge on left. Color brightest
      } else if(similarTo(bottomP, bottomLeftP, threshold)) {
        outimg.set(x*3, y*3+2, brightest(leftP, sameP)); //edge on bottom. Color brightest
      } else {
        outimg.set(x*3, y*3+2, sameP); //All different colors. fill same
      }
      //bottom right
      if(y == img.height-1 || x == img.width-1) {
        outimg.set(x*3+2, y*3+2, sameP); // fill edge
      } else if(similarTo(rightP, img.pixels[loc], threshold) || similarTo(bottomP, sameP, threshold)) {
        outimg.set(x*3+2, y*3+2, sameP); //fill edge same
      } else if(similarTo(bottomRightP, sameP, threshold)) {
        outimg.set(x*3+2, y*3+2, sameP); //fill corner same
      } else if(similarTo(rightP, bottomP, threshold)){
        outimg.set(x*3+2, y*3+2, rightP); //fill corner not same
      } else if(similarTo(rightP, bottomRightP, threshold)) {
        outimg.set(x*3+2, y*3+2, brightest(bottomP, sameP)); //edge on right. Color same
      } else if(similarTo(bottomP, bottomRightP, threshold)) {
        outimg.set(x*3+2, y*3+2, brightest(rightP, sameP)); //edge on bottom. Color same
      } else {
        outimg.set(x*3+2, y*3+2, sameP); //All different colors. fill same
      }
    }
  }
  return outimg;
}

//outputs brightest color. If equal, output first color.
color brightest(color color1, color color2) 
{
  //lower = brighter
  float dark1 = (255-red(color1) + 255-green(color1) + 255-blue(color1)) * (alpha(color1))/255;
  float dark2 = (255-red(color2) + 255-green(color2) + 255-blue(color2)) * (alpha(color2))/255;
  if(dark1 <= dark2) {
    return color1;
  }
  return color2;
}

//outputs weather the two colors are similar to eachother through a percentage. Less likely if alpha to avoid black+alpha connections.
boolean similarTo(color color1, color color2, float percentage) 
{
  //lower = brighter
  float difference = (abs(red(color1)-red(color2))/255 + abs(green(color1)-green(color2))/255 + abs(blue(color1)-blue(color2))/255)/3 + abs(alpha(color1)-alpha(color2))/255;
  return difference <= percentage;
}

//enlarge image by a factor of growthFactor. Outputs the enlarged image.
PImage enlarge(PImage img, int growthFactor) 
{
  PImage outimg = createImage(img.width*growthFactor, img.height*growthFactor, ARGB);
  for(int x = 0; x < img.width; x++){
    for(int y = 0; y < img.height; y++){
      int loc = x+y*img.width;
      //int loct = x*growth+y*width*growth;
      for(int i = 0; i < growthFactor; i++) {
        for(int j = 0; j < growthFactor; j++) {
          //pixels[loct+i+width*j] = img.pixels[loc];
          outimg.set(x*growthFactor+i, y*growthFactor+j, img.pixels[loc]);
        }
      }
    }
  }
  return outimg;
}

void customSave(PImage img, String name, String fileType) 
{
  switch(type) 
  {
    case "enlarge":
      img.save("output/L" + growth + name +   fileType);
      break;
    case "wuppo":
      img.save("output/W1" + name + fileType);
      break;
    case "wuppo2":
      img.save("output/WW1" + name + fileType);
      break;
    case "wuppo3":
      img.save("output/WWW1" + name + fileType);
      break;
    case "both1":
      img.save("output/W1L" + growth + name + fileType);
      break;
    case "both2":
      img.save("output/L" + growth + "W1" + name + fileType);
      break;
  }
}
