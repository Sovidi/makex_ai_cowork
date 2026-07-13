/*************************************************************
 *
 *  MathJax/config/local/local.js
 *
 *  Include changes and configuration local to your installation
 *  in this file.  For example, common macros can be defined here
 *  (see below).  To use this file, add "local/local.js" to the
 *  config array in MathJax.js or your MathJax.Hub.Config() call.
 *
 *  ---------------------------------------------------------------------
 *
 *  Copyright (c) 2009 Design Science, Inc.
 *
 *  Licensed under the Apache License, Version 2.0 (the "License");
 *  you may not use this file except in compliance with the License.
 *  You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 *  Unless required by applicable law or agreed to in writing, software
 *  distributed under the License is distributed on an "AS IS" BASIS,
 *  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *  See the License for the specific language governing permissions and
 *  limitations under the License.
 */

//MathJax.Hub.Config({
//    TeX: {imageFont: null, extensions: ["mhchem.js", "AMSsymbols.js", "AMSmath.js"]},
//    extensions: ["tex2jax.js", "mml2jax.js", "forminput.js"],
//    skipStartupTypeset: true,
//    showProcessingMessages: false,
//    jax: ["input/TeX", "input/MathML", "output/HTML-CSS"],
//    playerObject: "player",
//    messageStyle: "none"
//});

// console.log("makeXProLocal")

MathJax.Hub.Config({
  TeX: {
    imageFont: null,
    extensions: ['AMSmath.js', "mhchem.js", "AMSsymbols.js", "AMSmath.js", 'noErrors.js', 'noUndefined.js', "enclose.js", "cancel.js", "color.js"],
    Macros: {
      sslash: "⫽",
    }
  },
  extensions: ["tex2jax.js", "forminput.js"],
  skipStartupTypeset: true,
  showProcessingMessages: false,
  jax: ["input/TeX", "output/HTML-CSS"],
  playerObject: "player",
  showMathMenu: false,
  messageStyle: "none",
  "HTML-CSS": {
    availableFonts: ["TeX"],
    //undefinedFamily:"MathJax_Main, 'Noto Serif KR' ,'Arial Unicode MS',serif",
    undefinedFamily: "MathJax_Main,'Arial Unicode MS','Arial', 'Noto Sans KR', 'Noto serif', 'DejaVu Sans',serif",
    scale: 94
  }
});

//MathJax.Hub.Config({"v1.0-compatible":false});
MathJax.Hub.Register.StartupHook("End Jax", function () {
  //    console.log("mathjax 2.1 Loaded");
  var jax = "HTML-CSS";
  return MathJax.Hub.setRenderer(jax);
});

MathJax.Ajax.loadComplete("[MathJax]/config/local/makeXProLocal.js");

