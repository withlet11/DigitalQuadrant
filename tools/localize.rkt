#lang racket

;; ============================================================
;; Constants
;; ============================================================

(define tools-ignore-typos "tools:ignore=\"Typos\"")


;; ============================================================
;; Data
;; ============================================================
;; Instructions:
;; - The default language is "en". Specify other languages using
;;   codes such as "ja-rJP".
;; - Use "*" to mark strings that should not be translated.
;;   These strings are included only in the default file and are
;;   marked with translatable="false".
;; - Specify the output directories for localized files in
;;   `lang-list`.
;; - Specify the strings in `value-list`.
;; - Specify additional attributes after the string.

(define lang-list '((en "../app/src/main/res/values/strings.xml")
                    (ja "../app/src/main/res/values-ja-rJP/strings.xml")))

(define value-list
  `(("app_name"
     ((en "Digital Quadrant")
      (ja "Digital Quadrant")))
    ("requestPermission"
     ((en "Request permission")
      (ja "権限のリクエスト")))
    ("intro_message"
     ((en "Intro message")
      (ja "イントロ")))
    ("ok"
     ((en "OK")
      (ja "OK")))
    ("cancel"
     ((en "Cancel")
      (ja "キャンセル")))
    ("cameraError"
     ((en "Camera error")
      (ja "カメラエラー")))
    ("picture"
     ((en "Picture")
      (ja "写真")))
    ("description_info"
     ((en "Description Information")
      (ja "詳細情報")))
    ("license"
     ((en "License")
      (ja "ライセンス")))
    ("opensource_licenses"
     ((en "Opensource License")
      (ja "オープンソースライセンス")))
    ("app_license"
     ((* "Copyright 2020-2026 Yasuhiro Yamakawa &lt;withlet11@gmail.com&gt;\\n\\n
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
        DEALINGS IN THE SOFTWARE. "
         ,tools-ignore-typos)))
    ("autoHold"
     ((* "Auto Hold")))))
  

;; ============================================================
;; Processing
;; ============================================================
;; Usage:
;;   racket localize.rkt
;;
;; Run from the directory containing this file.
;;
;; Revision history:
;; - 2026-10-18: Initial version.

(define translatable-false "translatable=\"false\"")

(define (create-xml-doc lst lang)
  `("<?xml version=\"1.0\" encoding=\"utf-8\"?>"
    "<resources xmlns:tools=\"http://schemas.android.com/tools\">"
    ,@(filter
       string?
       (flatten
        (map (lambda (x)
               (let ([name (first x)]
                     [entries (second x)])
                 (if (eq? entries 'plurals)
                     (let ([val (get-entry (third x) lang)])
                       (if (list? (car val))
                           `(,(string-append
                               "    <plurals name=\"" name "\">")
                             ,(create-plurals-element (car val))
                             "</plurals>")
                           (error "wrong plural entry" lang val)))
                     (let ([entry (get-entry entries lang)])
                       (and entry
                            (let ([content (car entry)]
                                  [attrs (cdr entry)])
                              (string-append
                               "    <string "
                               (string-join
                                `(,(string-append "name=\"" name "\"")
                                  ,@attrs)
                                " ")
                               ">"
                               content
                               "</string>")))))))
             lst)))
    "</resources>"))

(define (get-entry entries lang)
  (cond [(assq lang entries) => cdr]
        [(assq '* entries)
         => (lambda (default-entry)
              (and (eq? lang 'en)
                   (let ([content (cadr default-entry)]
                         [attrs (cddr default-entry)])
                     `(,content ,translatable-false ,@attrs))))]
        [else (error "missing localized strings" lang entries)]))

(define (create-plurals-element entries)
  (map (lambda (x)
         (let ([attr (first x)] [content (second x)])
           (string-append
            "        <item quantity=\"" attr "\">" content "</item>")))
       entries))

(for-each (lambda (x)
            (let ([lang (first x)]
                  [path (second x)])
              (call-with-output-file (string->path path)
                (lambda (out)
                  (for-each (lambda (ln) (displayln ln out))
                            (create-xml-doc value-list lang)))
                #:exists 'replace)))
          lang-list)

(displayln "Completed!")
