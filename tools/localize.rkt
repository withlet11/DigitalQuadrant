#lang racket

(define lang-list '((en "../app/src/main/res/values/strings.xml")
                    (ja "../app/src/main/res/values-ja-rJP/strings.xml")))

(define value-list
  '(("app_name"
     ((en . "Digital Quadrant")
      (ja . "Digital Quadrant")))
    ("requestPermission"
     ((en . "Request permission")
      (ja . "権限のリクエスト")))
    ("intro_message"
     ((en . "Intro message")
      (ja . "イントロ")))
    ("ok"
     ((en . "OK")
      (ja . "OK")))
    ("cancel"
     ((en . "Cancel")
      (ja . "キャンセル")))
    ("cameraError"
     ((en . "Camera error")
      (ja . "カメラエラー")))
    ("picture"
     ((en . "Picture")
      (ja . "写真")))
    ("description_info"
     ((en . "Description Information")
      (ja . "詳細情報")))
    ("license"
     ((en . "License")
      (ja . "ライセンス")))
    ("opensource_licenses"
     ((en . "Opensource License")
      (ja . "オープンソースライセンス")))
    ("app_license"
     ((* . "Copyright 2020-2026 Yasuhiro Yamakawa &lt;withlet11@gmail.com&gt;\\n\\n
        Permission is hereby granted, free of charge, to any person obtaining a copy of this
        software and associated documentation files (the \"Software\"), to deal in the Software
        without restriction, including without limitation the rights to use, copy, modify, merge,
        publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons
        to whom the Software is furnished to do so, subject to the following conditions:\\n\\n
        The above copyright notice and this permission notice shall be included in all copies or
        substantial portions of the Software.\\n\\n
        THE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED,
        INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR
        PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE
        FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
        OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
        DEALINGS IN THE SOFTWARE. "))
     "tools:ignore=\"Typos")
    ("autoHold"
     ((* . "Auto Hold")))))
  
(define (whole-xml-create lst lang)
  `("<?xml version=\"1.0\" encoding=\"utf-8\"?>"
    ;; "<resources xmlns:tools=\"http://schemas.android.com/tools\">"
    "<resources>"
    ,@(filter
       string?
       (map (lambda (x)
              (let ([name (first x)]
                    [val (get-value (second x) lang)])
                (and val
                     (if (list? val)
                         (and (eq? lang 'en)
                              (string-append
                               "    <string name=\""
                               name
                               "\" translatable=\"false\">"
                               (second val)
                               "</string>"))
                         (string-append
                          "    <string name=\""
                          name
                          "\">"
                          val
                          "</string>")))))
            lst))
    "</resources>"))

(define (get-value vals lang)
  (let ([val (assq lang vals)])
    (or (and val
             (normalize (cdr val)))
        (let ([val (assq '* vals)])
          (and val
               `(#t ,(normalize (cdr val))))))))
  
(define (normalize text)
  ;; (string-replace text "\"" "\\\""))
  text)

(map (lambda (x)
       (let ([lang (first x)]
             [path (second x)])
         (call-with-output-file (string->path path)
           (lambda (out)
             (for-each (lambda (ln) (displayln ln out))
                       (whole-xml-create value-list lang)))
           #:exists 'replace)))
     lang-list)

(displayln "Completed!")
