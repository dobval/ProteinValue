/// Verbatim hOCR output of Tesseract 5.5 (`bul+eng`, default page
/// segmentation) on the column-layout fixtures under `download/test-labels/`.
/// Kept character-for-character so layout regressions against the real
/// engine output are caught by the unit tests.
library;

const String enColumnHocr = r'''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN"
    "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="en" lang="en">
 <head>
  <title></title>
  <meta http-equiv="Content-Type" content="text/html;charset=utf-8"/>
  <meta name='ocr-system' content='tesseract 5.5.0' />
  <meta name='ocr-capabilities' content='ocr_page ocr_carea ocr_par ocr_line ocrx_word ocrp_dir ocrp_lang ocrp_wconf'/>
 </head>
 <body>
  <div class='ocr_page' id='page_1' title='image "/home/z/my-project/download/test-labels/label-en-column.png"; bbox 0 0 1000 1400; ppageno 0; scan_res 70 70'>
   <div class='ocr_photo' id='block_1_1' title="bbox 24 21 977 1380"></div>
   <div class='ocr_carea' id='block_1_2' title="bbox 84 108 280 138">
    <p class='ocr_par' id='par_1_1' lang='eng' title="bbox 84 108 280 138">
     <span class='ocr_line' id='line_1_1' title="bbox 84 108 280 138; baseline 0 0; x_size 35.38298; x_descenders 5.3829789; x_ascenders 7">
      <span class='ocrx_word' id='word_1_1' title='bbox 84 108 280 138; x_wconf 95'>Nutrition</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_3' title="bbox 84 268 205 301">
    <p class='ocr_par' id='par_1_2' lang='eng' title="bbox 84 268 205 301">
     <span class='ocr_line' id='line_1_2' title="bbox 84 268 205 301; baseline 0 -7; x_size 33; x_descenders 7; x_ascenders 6">
      <span class='ocrx_word' id='word_1_2' title='bbox 84 268 205 301; x_wconf 96'>Energy</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_4' title="bbox 84 477 203 504">
    <p class='ocr_par' id='par_1_3' lang='eng' title="bbox 84 477 203 504">
     <span class='ocr_line' id='line_1_3' title="bbox 84 477 203 504; baseline 0 0; x_size 32.365852; x_descenders 5.3658538; x_ascenders 7">
      <span class='ocrx_word' id='word_1_3' title='bbox 84 477 203 504; x_wconf 95'>Protein</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_5' title="bbox 82 582 325 616">
    <p class='ocr_par' id='par_1_4' lang='eng' title="bbox 82 582 325 616">
     <span class='ocr_line' id='line_1_4' title="bbox 82 582 325 616; baseline 0 -7; x_size 34; x_descenders 7; x_ascenders 7">
      <span class='ocrx_word' id='word_1_4' title='bbox 82 582 325 616; x_wconf 96'>Carbohydrate</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_6' title="bbox 82 687 361 721">
    <p class='ocr_par' id='par_1_5' lang='eng' title="bbox 82 687 361 721">
     <span class='ocr_line' id='line_1_5' title="bbox 82 687 361 721; baseline 0 -7; x_size 34; x_descenders 7; x_ascenders 7">
      <span class='ocrx_word' id='word_1_5' title='bbox 82 687 115 714; x_wconf 96'>of</span>
      <span class='ocrx_word' id='word_1_6' title='bbox 128 687 228 714; x_wconf 96'>which</span>
      <span class='ocrx_word' id='word_1_7' title='bbox 244 694 361 721; x_wconf 96'>sugars</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_7' title="bbox 84 793 132 819">
    <p class='ocr_par' id='par_1_6' lang='eng' title="bbox 84 793 132 819">
     <span class='ocr_line' id='line_1_6' title="bbox 84 793 132 819; baseline 0 0; x_size 31.714287; x_descenders 5.7142859; x_ascenders 6">
      <span class='ocrx_word' id='word_1_8' title='bbox 84 793 132 819; x_wconf 96'>Fat</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_8' title="bbox 82 897 148 924">
    <p class='ocr_par' id='par_1_7' lang='eng' title="bbox 82 897 148 924">
     <span class='ocr_line' id='line_1_7' title="bbox 82 897 148 924; baseline 0 0; x_size 32.714287; x_descenders 5.7142859; x_ascenders 7">
      <span class='ocrx_word' id='word_1_9' title='bbox 82 897 148 924; x_wconf 96'>Salt</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_9' title="bbox 84 1093 480 1132">
    <p class='ocr_par' id='par_1_8' lang='eng' title="bbox 84 1093 480 1132">
     <span class='ocr_caption' id='line_1_8' title="bbox 84 1093 480 1132; baseline 0 -9; x_size 39; x_descenders 9; x_ascenders 7">
      <span class='ocrx_word' id='word_1_10' title='bbox 84 1094 159 1123; x_wconf 95'>Net</span>
      <span class='ocrx_word' id='word_1_11' title='bbox 176 1093 340 1132; x_wconf 95'>weight:</span>
      <span class='ocrx_word' id='word_1_12' title='bbox 361 1093 439 1123; x_wconf 94' lang='bul'>500</span>
      <span class='ocrx_word' id='word_1_13' title='bbox 457 1100 480 1132; x_wconf 90'>g</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_10' title="bbox 563 108 1000 147">
    <p class='ocr_par' id='par_1_9' lang='eng' title="bbox 563 108 1000 147">
     <span class='ocr_textfloat' id='line_1_9' title="bbox 563 108 1000 147; baseline 0 -9; x_size 38; x_descenders 8; x_ascenders 7">
      <span class='ocrx_word' id='word_1_14' title='bbox 563 115 636 146; x_wconf 95'>per</span>
      <span class='ocrx_word' id='word_1_15' title='bbox 653 108 731 138; x_wconf 87'>100</span>
      <span class='ocrx_word' id='word_1_16' title='bbox 749 115 772 147; x_wconf 91' lang='bul'>д</span>
      <span class='ocrx_word' id='word_1_17' title='bbox 793 115 866 146; x_wconf 95'>per</span>
      <span class='ocrx_word' id='word_1_18' title='bbox 882 108 933 138; x_wconf 91'>30</span>
      <span class='ocrx_word' id='word_1_19' title='bbox 958 120 967 133; x_wconf 66'>gq</span>
      <span class='ocrx_word' id='word_1_20' title='bbox 994 115 1000 138; x_wconf 84'>:</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_11' title="bbox 564 267 691 301">
    <p class='ocr_par' id='par_1_10' lang='eng' title="bbox 564 267 691 301">
     <span class='ocr_line' id='line_1_10' title="bbox 564 267 691 301; baseline 0 -7; x_size 35.466667; x_descenders 8.8666668; x_ascenders 8.8666668">
      <span class='ocrx_word' id='word_1_21' title='bbox 564 268 650 294; x_wconf 96'>1430</span>
      <span class='ocrx_word' id='word_1_22' title='bbox 666 267 691 301; x_wconf 89'>kJ</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_12' title="bbox 563 372 738 404">
    <p class='ocr_par' id='par_1_11' lang='eng' title="bbox 563 372 738 404">
     <span class='ocr_line' id='line_1_11' title="bbox 563 372 738 404; baseline 0 -5; x_size 32; x_descenders 5; x_ascenders 7">
      <span class='ocrx_word' id='word_1_23' title='bbox 563 372 639 404; x_wconf 96'>(342</span>
      <span class='ocrx_word' id='word_1_24' title='bbox 657 372 738 404; x_wconf 91'>kcal)</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_13' title="bbox 564 478 672 511">
    <p class='ocr_par' id='par_1_12' lang='eng' title="bbox 564 478 672 511">
     <span class='ocr_line' id='line_1_12' title="bbox 564 478 672 511; baseline 0 -7; x_size 47.25; x_descenders 7.5; x_ascenders 13.25">
      <span class='ocrx_word' id='word_1_25' title='bbox 564 478 672 511; x_wconf 88'>12.59</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_14' title="bbox 563 583 649 616">
    <p class='ocr_par' id='par_1_13' lang='bul' title="bbox 563 583 649 616">
     <span class='ocr_line' id='line_1_13' title="bbox 563 583 649 616; baseline 0 -7; x_size 33; x_descenders 7; x_ascenders 6">
      <span class='ocrx_word' id='word_1_26' title='bbox 563 583 649 616; x_wconf 90'>3.29</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_15' title="bbox 563 688 649 721">
    <p class='ocr_par' id='par_1_14' lang='bul' title="bbox 563 688 649 721">
     <span class='ocr_line' id='line_1_14' title="bbox 563 688 649 721; baseline 0 -7; x_size 33; x_descenders 7; x_ascenders 6">
      <span class='ocrx_word' id='word_1_27' title='bbox 563 688 649 721; x_wconf 90'>3.29</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_16' title="bbox 562 793 649 826">
    <p class='ocr_par' id='par_1_15' lang='eng' title="bbox 562 793 649 826">
     <span class='ocr_line' id='line_1_15' title="bbox 562 793 649 826; baseline 0 -7; x_size 33; x_descenders 7; x_ascenders 6">
      <span class='ocrx_word' id='word_1_28' title='bbox 562 793 649 826; x_wconf 86'>O.lg</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_17' title="bbox 562 898 672 931">
    <p class='ocr_par' id='par_1_16' lang='eng' title="bbox 562 898 672 931">
     <span class='ocr_line' id='line_1_16' title="bbox 562 898 672 931; baseline 0 -7; x_size 47.25; x_descenders 7.5; x_ascenders 13.25">
      <span class='ocrx_word' id='word_1_29' title='bbox 562 898 638 924; x_wconf 87'>0.06</span>
      <span class='ocrx_word' id='word_1_30' title='bbox 654 904 672 931; x_wconf 87'>g</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_18' title="bbox 792 267 898 301">
    <p class='ocr_par' id='par_1_17' lang='eng' title="bbox 792 267 898 301">
     <span class='ocr_textfloat' id='line_1_17' title="bbox 792 267 898 301; baseline 0 -7; x_size 35.5; x_descenders 8.875; x_ascenders 8.875">
      <span class='ocrx_word' id='word_1_31' title='bbox 792 268 856 294; x_wconf 96'>429</span>
      <span class='ocrx_word' id='word_1_32' title='bbox 873 267 898 301; x_wconf 91' lang='bul'>К)</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_19' title="bbox 793 372 968 404">
    <p class='ocr_par' id='par_1_18' lang='eng' title="bbox 793 372 968 404">
     <span class='ocr_textfloat' id='line_1_18' title="bbox 793 372 968 404; baseline 0 -5; x_size 32; x_descenders 5; x_ascenders 7">
      <span class='ocrx_word' id='word_1_33' title='bbox 793 372 870 404; x_wconf 96'>(103</span>
      <span class='ocrx_word' id='word_1_34' title='bbox 887 372 968 404; x_wconf 86'>kcal)</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_20' title="bbox 793 478 879 511">
    <p class='ocr_par' id='par_1_19' lang='eng' title="bbox 793 478 879 511">
     <span class='ocr_line' id='line_1_19' title="bbox 793 478 879 511; baseline 0 -7; x_size 33; x_descenders 7; x_ascenders 6">
      <span class='ocrx_word' id='word_1_35' title='bbox 793 478 879 511; x_wconf 87'>3.8g</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_21' title="bbox 794 583 879 616">
    <p class='ocr_par' id='par_1_20' lang='bul' title="bbox 794 583 879 616">
     <span class='ocr_line' id='line_1_20' title="bbox 794 583 879 616; baseline 0 -7; x_size 33; x_descenders 7; x_ascenders 6">
      <span class='ocrx_word' id='word_1_36' title='bbox 794 583 879 616; x_wconf 92'>1.09</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_22' title="bbox 794 688 879 721">
    <p class='ocr_par' id='par_1_21' lang='bul' title="bbox 794 688 879 721">
     <span class='ocr_line' id='line_1_21' title="bbox 794 688 879 721; baseline 0 -7; x_size 33; x_descenders 7; x_ascenders 6">
      <span class='ocrx_word' id='word_1_37' title='bbox 794 688 879 721; x_wconf 92'>1.09</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_23' title="bbox 792 793 902 826">
    <p class='ocr_par' id='par_1_22' lang='bul' title="bbox 792 793 902 826">
     <span class='ocr_line' id='line_1_22' title="bbox 792 793 902 826; baseline 0 -7; x_size 47.25; x_descenders 7.5; x_ascenders 13.25">
      <span class='ocrx_word' id='word_1_38' title='bbox 792 793 902 826; x_wconf 91'>0.039</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_24' title="bbox 792 898 902 931">
    <p class='ocr_par' id='par_1_23' lang='eng' title="bbox 792 898 902 931">
     <span class='ocr_line' id='line_1_23' title="bbox 792 898 902 931; baseline 0 -7; x_size 47.25; x_descenders 7.5; x_ascenders 13.25">
      <span class='ocrx_word' id='word_1_39' title='bbox 792 898 866 924; x_wconf 85'>0.02</span>
      <span class='ocrx_word' id='word_1_40' title='bbox 884 904 902 931; x_wconf 85'>g</span>
     </span>
    </p>
   </div>
  </div>
 </body>
</html>
''';

const String bgColumnHocr = r'''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN"
    "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="en" lang="en">
 <head>
  <title></title>
  <meta http-equiv="Content-Type" content="text/html;charset=utf-8"/>
  <meta name='ocr-system' content='tesseract 5.5.0' />
  <meta name='ocr-capabilities' content='ocr_page ocr_carea ocr_par ocr_line ocrx_word ocrp_dir ocrp_lang ocrp_wconf'/>
 </head>
 <body>
  <div class='ocr_page' id='page_1' title='image "/home/z/my-project/download/test-labels/label-bg-column.png"; bbox 0 0 1000 1400; ppageno 0; scan_res 70 70'>
   <div class='ocr_carea' id='block_1_1' title="bbox 82 108 496 146">
    <p class='ocr_par' id='par_1_1' lang='bul' title="bbox 82 108 496 146">
     <span class='ocr_caption' id='line_1_1' title="bbox 82 108 496 146; baseline 0 -8; x_size 36; x_descenders 6; x_ascenders 7">
      <span class='ocrx_word' id='word_1_1' title='bbox 82 108 250 146; x_wconf 96'>Средни</span>
      <span class='ocrx_word' id='word_1_2' title='bbox 269 108 496 138; x_wconf 96'>стойности</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_2' title="bbox 82 266 961 929">
    <p class='ocr_par' id='par_1_2' lang='bul' title="bbox 84 266 961 404">
     <span class='ocr_line' id='line_1_2' title="bbox 84 266 951 301; baseline 0 -7; x_size 34; x_descenders 6; x_ascenders 8">
      <span class='ocrx_word' id='word_1_3' title='bbox 84 266 280 301; x_wconf 96'>Енергийна</span>
      <span class='ocrx_word' id='word_1_4' title='bbox 296 266 466 294; x_wconf 96'>стойност</span>
      <span class='ocrx_word' id='word_1_5' title='bbox 564 268 650 294; x_wconf 91'>1050</span>
      <span class='ocrx_word' id='word_1_6' title='bbox 666 268 744 300; x_wconf 88'>кДж</span>
      <span class='ocrx_word' id='word_1_7' title='bbox 793 268 856 294; x_wconf 92'>315</span>
      <span class='ocrx_word' id='word_1_8' title='bbox 873 268 951 300; x_wconf 64'>кДж</span>
     </span>
     <span class='ocr_line' id='line_1_3' title="bbox 563 372 961 404; baseline 0 -5; x_size 32; x_descenders 5; x_ascenders 7">
      <span class='ocrx_word' id='word_1_9' title='bbox 563 372 641 404; x_wconf 93'>(250</span>
      <span class='ocrx_word' id='word_1_10' title='bbox 657 372 754 404; x_wconf 92'>ккал)</span>
      <span class='ocrx_word' id='word_1_11' title='bbox 793 372 847 404; x_wconf 93'>(75</span>
      <span class='ocrx_word' id='word_1_12' title='bbox 864 372 961 404; x_wconf 92'>ккал)</span>
     </span>
    </p>

    <p class='ocr_par' id='par_1_3' lang='bul' title="bbox 84 478 876 509">
     <span class='ocr_line' id='line_1_4' title="bbox 84 478 876 509; baseline 0 -5; x_size 31; x_descenders 5; x_ascenders 6">
      <span class='ocrx_word' id='word_1_13' title='bbox 84 478 243 504; x_wconf 92'>Мазнини</span>
      <span class='ocrx_word' id='word_1_14' title='bbox 564 478 669 509; x_wconf 88'>11,0г</span>
      <span class='ocrx_word' id='word_1_15' title='bbox 793 478 876 509; x_wconf 44' lang='eng'>3,37</span>
     </span>
    </p>

    <p class='ocr_par' id='par_1_4' lang='bul' title="bbox 82 583 876 614">
     <span class='ocr_line' id='line_1_5' title="bbox 82 583 876 614; baseline 0 -5; x_size 31; x_descenders 5; x_ascenders 6">
      <span class='ocrx_word' id='word_1_16' title='bbox 82 589 122 609; x_wconf 96'>от</span>
      <span class='ocrx_word' id='word_1_17' title='bbox 137 589 243 609; x_wconf 96'>които</span>
      <span class='ocrx_word' id='word_1_18' title='bbox 259 589 431 609; x_wconf 96'>наситени</span>
      <span class='ocrx_word' id='word_1_19' title='bbox 563 583 646 614; x_wconf 85'>5,0г</span>
      <span class='ocrx_word' id='word_1_20' title='bbox 794 583 876 614; x_wconf 63'>1,5г</span>
     </span>
    </p>

    <p class='ocr_par' id='par_1_5' lang='bul' title="bbox 84 688 876 721">
     <span class='ocr_line' id='line_1_6' title="bbox 84 688 876 721; baseline 0 -7; x_size 31; x_descenders 5; x_ascenders 6">
      <span class='ocrx_word' id='word_1_21' title='bbox 84 688 350 721; x_wconf 96'>Въглехидрати</span>
      <span class='ocrx_word' id='word_1_22' title='bbox 562 688 646 719; x_wconf 72' lang='eng'>4,77</span>
      <span class='ocrx_word' id='word_1_23' title='bbox 794 688 845 719; x_wconf 87'>1,4</span>
      <span class='ocrx_word' id='word_1_24' title='bbox 862 694 876 714; x_wconf 95'>г</span>
     </span>
    </p>

    <p class='ocr_par' id='par_1_6' lang='bul' title="bbox 82 793 876 826">
     <span class='ocr_line' id='line_1_7' title="bbox 82 793 876 826; baseline 0 -7; x_size 31; x_descenders 5; x_ascenders 6">
      <span class='ocrx_word' id='word_1_25' title='bbox 82 799 122 819; x_wconf 96'>от</span>
      <span class='ocrx_word' id='word_1_26' title='bbox 137 799 243 819; x_wconf 96'>които</span>
      <span class='ocrx_word' id='word_1_27' title='bbox 258 799 383 826; x_wconf 96'>захари</span>
      <span class='ocrx_word' id='word_1_28' title='bbox 562 793 581 819; x_wconf 33'>4</span>
      <span class='ocrx_word' id='word_1_29' title='bbox 632 799 646 819; x_wconf 33'>1г</span>
      <span class='ocrx_word' id='word_1_30' title='bbox 794 793 876 824; x_wconf 90'>1,2г</span>
     </span>
    </p>

    <p class='ocr_par' id='par_1_7' lang='bul' title="bbox 84 898 876 929">
     <span class='ocr_line' id='line_1_8' title="bbox 84 898 876 929; baseline 0 -5; x_size 31; x_descenders 5; x_ascenders 6">
      <span class='ocrx_word' id='word_1_31' title='bbox 84 898 241 929; x_wconf 92'>Белтъци</span>
      <span class='ocrx_word' id='word_1_32' title='bbox 793 898 844 929; x_wconf 9'>3,</span>
      <span class='ocrx_word' id='word_1_33' title='bbox 862 904 876 924; x_wconf 9'>8г</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_3' title="bbox 82 1003 147 1029">
    <p class='ocr_par' id='par_1_8' lang='bul' title="bbox 82 1003 147 1029">
     <span class='ocr_line' id='line_1_9' title="bbox 82 1003 147 1029; baseline 0 0; x_size 31.365854; x_descenders 5.3658538; x_ascenders 6">
      <span class='ocrx_word' id='word_1_34' title='bbox 82 1003 147 1029; x_wconf 96'>Сол</span>
     </span>
    </p>
   </div>
   <div class='ocr_carea' id='block_1_4' title="bbox 84 1198 508 1228">
    <p class='ocr_par' id='par_1_9' lang='bul' title="bbox 84 1198 508 1228">
     <span class='ocr_line' id='line_1_10' title="bbox 84 1198 508 1228; baseline 0 0; x_size 35.38298; x_descenders 5.3829789; x_ascenders 7">
      <span class='ocrx_word' id='word_1_35' title='bbox 84 1199 217 1228; x_wconf 92'>Нетно</span>
      <span class='ocrx_word' id='word_1_36' title='bbox 233 1205 373 1228; x_wconf 96'>тегло:</span>
      <span class='ocrx_word' id='word_1_37' title='bbox 394 1198 472 1228; x_wconf 94'>500</span>
      <span class='ocrx_word' id='word_1_38' title='bbox 491 1206 508 1228; x_wconf 94'>г</span>
     </span>
    </p>
   </div>
   <div class='ocr_photo' id='block_1_5' title="bbox 24 24 977 1377"></div>
  </div>
 </body>
</html>
''';
