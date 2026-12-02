;;; -*- lexical-binding: t; -*-

  (require 'package)

  (add-to-list 'package-archives
               '("melpa" . "https://melpa.org/packages/")
  	     t)

  ;; Prioritize ELPA repositories over MELPA.
  (setq package-archive-priorities
        '(("gnu" . 30)
  	("nongnu" . 20)
  	("melpa" . 10)))

  ;; Define and create directories for Emacs backup files.
  (defconst dem-backup-directory
    (expand-file-name "backups/" dem-var-directory))

  (make-directory dem-backup-directory t)

  ;; Configure backup files.
  (setq backup-directory-alist
        `(("." . ,dem-backup-directory))
        version-control t
        kept-new-versions 5
        kept-old-versions 2
        delete-old-versions t
        backup-by-copying t)

  ;; Define and create directory for auto-save files.
  (defconst dem-auto-save-directory
    (expand-file-name "auto-save/" dem-var-directory))

    (make-directory dem-auto-save-directory t)

    (setq auto-save-file-name-transforms
  	`((".*" ,dem-auto-save-directory t)))

  ;; Setup custom.el but don't load it on startup.
  (setq custom-file
        (expand-file-name "custom.el" dem-var-directory))

  ;; Preserve minibuffer history between Emacs sessions.
  (setq savehist-file
       (expand-file-name "savehist" dem-var-directory))
  
  (savehist-mode 1)

  (setq multisession-directory
        (expand-file-name "multisession/" dem-var-directory))

  (put 'upcase-region 'disabled nil)
  (put 'downcase-region 'disabled nil)

  (use-package abbrev
    :ensure nil
    :hook
    (text-mode . abbrev-mode)
    :custom
    (save-abbrevs 'silently)
    (abbrev-file-name
     (expand-file-name "abbrev_defs" dem-var-directory)))

  ;; Refresh file and non-file buffers when their underlying data changes.
  (setq global-auto-revert-non-file-buffers t)
  (global-auto-revert-mode 1)

  (use-package modus-themes
    :ensure t)

  (use-package ef-themes
    :ensure t)

  (use-package doric-themes
    :ensure t)

  (use-package standard-themes
    :ensure t
    :demand t
    :config
    (load-theme 'standard-light-tinted t)) ; preferred theme at the moment

  (set-face-attribute 'default nil
  		    :family "Aporetic Serif Mono"
  		    :height 180)

  (set-face-attribute 'variable-pitch nil
  		    :family "Aporetic Serif")

  (set-face-attribute 'fixed-pitch nil
  		    :family "Aporetic Serif Mono")

  ;; Use variable pitch as a default for text-derived modes.
  (add-hook 'text-mode-hook #'variable-pitch-mode)

  ;; Ensure org code blocks use fixed-pitch.
  (with-eval-after-load 'org
    (set-face-attribute 'org-block nil :inherit 'fixed-pitch)
    (set-face-attribute 'org-code nil :inherit 'fixed-pitch)
    (set-face-attribute 'org-verbatim nil :inherit 'fixed-pitch)
    (set-face-attribute 'org-checkbox nil :inherit 'fixed-pitch)
    (set-face-attribute 'org-table nil :inherit 'fixed-pitch))

  ;; Ledger mode needs fixed-pitch.
  (add-hook 'ledger-mode-hook (lambda () (variable-pitch-mode -1)))

  ;; Smooth trackpad scrolling.
  (pixel-scroll-precision-mode 1)

  ;; Deleted files and directories go to the trash.
  (setq delete-by-moving-to-trash t)

  (use-package windmove
    :if dem-macos-p
    :ensure nil
    :config
    (windmove-default-keybindings 'super))

  (global-set-key (kbd "C-x C-n") #'other-window)

  (global-set-key
   (kbd "C-x C-p")
   (lambda ()
     (interactive)
     (other-window -1)))

  (use-package vertico
  :ensure t
  :init
  (vertico-mode 1))

(use-package marginalia
  :ensure t
  :init
  (marginalia-mode 1))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides
   '((file (styles basic partial-completion)))))

  (use-package bookmark
    :ensure nil
    :custom
    (bookmark-default-file
     (expand-file-name "bookmarks" dem-var-directory)))

  ;; Quick register shortcut to this file's symbolic link
  (set-register ?c `(file . ,(expand-file-name "dem-emacs.org" user-emacs-directory)))

  ;; Make Dired better behaved.
  (use-package dired
    :ensure nil
    :hook
    ((dired-mode . dired-hide-details-mode)
     (dired-mode . hl-line-mode))
    :custom
    (dired-dwim-target t)) ; used for copying from one dired buffer to another

  ;; Use evil-mode for Vim-like editing in text and prog-mode buffers.
  ;; Note that I use C-u for scrolling, like in Vim.  However,
  ;; in Insert mode, C-u acts like it does in Emacs, which is handy.
  (use-package evil
    :ensure t
    :init
    (setq 
     evil-want-integration t
     evil-want-keybinding nil
     evil-want-C-u-scroll t 
     ; Below might be useful in terminal Emacs, but will comment out for now.
     ;evil-want-C-i-jump nil
     evil-undo-system 'undo-redo)

    ;; Work around Evil 1.15.0 bug under Emacs 31.
    ;; Remove when a fixed Evil release reaches GNU/NonGNU ELPA.
    (defvar evil-mode-buffers nil)
    
    :config
    ;; Make vertical movement keys follow visual rather than logical lines.
    (define-key evil-normal-state-map [remap evil-next-line] #'evil-next-visual-line)
    (define-key evil-normal-state-map [remap evil-previous-line]  #'evil-previous-visual-line)
    (define-key evil-motion-state-map [remap evil-next-line] #'evil-next-visual-line)
    (define-key evil-motion-state-map [remap evil-previous-line]  #'evil-previous-visual-line)
    
    (setq-default evil-cross-lines t) ; motion keys go to next line
    
    (defun dem-toggle-evil-local-mode ()
      "Toggle Evil in the current buffer."
      (interactive)
      (if evil-local-mode
          (progn
            (evil-local-mode -1)
            (message "Evil disabled in this buffer"))
        (evil-local-mode 1)
        (message "Evil enabled in this buffer")))

    (global-set-key (kbd "C-c e") #'dem-toggle-evil-local-mode)

    (defun dem-enable-evil-for-selected-modes ()
      "Enable Evil only in buffers derived from text or programming modes."
      (when (derived-mode-p 'text-mode 'prog-mode)
        (evil-local-mode 1)))

    (add-hook 'after-change-major-mode-hook #'dem-enable-evil-for-selected-modes))

  ;; use evil-matchit to match more tags with "%"
  (use-package evil-matchit
    :ensure t
    :config
    (global-evil-matchit-mode 1))

  ;; implement number functions
  (use-package evil-numbers
    :ensure t
    :bind
    (:map evil-normal-state-map
    	("C-=" . evil-numbers/inc-at-pt)
    	("C--" . evil-numbers/dec-at-pt)))

  (use-package org
    :ensure nil
    
    :init
    ;; We must define org-directory here even though it is the
    ;; default, to avoid an uninitialized variable error on startup.
    (setq org-directory "~/org" 
        org-default-notes-file
          (expand-file-name "inbox.org" org-directory))
    (setq org-agenda-files
          '("inbox.org"
            "personal.org"
            "home.org"
            "epstudios.org"
            "family.org"
  	  "travel.org"
            "org.org"))
    (setq org-todo-keywords
          '((sequence "TODO(t)" "NEXT(n)" "|" "DONE(d!)")
            (sequence "PENDING(p)" "WAITING(w@/!)" "HOLD(h@/!)" "SOMEDAY(s@/!)" "|" "CANCELLED(c@/!)")))
    (setq org-capture-templates
          '(("t" "todo" entry
             (file+headline org-default-notes-file "Tasks")
             "* TODO %?\n%U\n%a\n")))

    :bind
    (("C-c l" . org-store-link)
     ("C-c a" . org-agenda)
     ("C-c c" . org-capture)
     ("C-c b" . org-switchb))

    :hook
    (org-mode . visual-line-mode)

    :custom
    (org-agenda-include-diary t)
    (org-src-fontify-natively t)
    (org-src-tab-acts-natively t)
    (org-src-preserve-indentation t)
    (org-hide-leading-stars t)
    (org-startup-indented t)
    (org-hide-emphasis-markers t)
    (org-log-done 'time)
    (org-log-into-drawer "LOGBOOK")
    (org-id-locations-file (expand-file-name "org-id-locations" dem-var-directory))
    (org-tags-column 0)) ; tags are just after headline
  ;; Other options
  ;; to be tested to see if these are indeed useful
  ;; (org-M-RET-may-split-line '((default . nil)))
  ;; (org-insert-heading-respect-content t)

  ;; org-appear-mode shows and hides emphasis delimiters
  (use-package org-appear
    :ensure t
    :hook (org-mode . org-appear-mode))

  (use-package htmlize
    :ensure t
    :after org)

  (use-package evil-org
    :ensure t
    :after (evil org)
    :hook
    (org-mode . evil-org-mode)
    :config
    (evil-org-set-key-theme))

  (setq org-agenda-custom-commands
        '(
          ;; To be developed to be main custom agenda view.
          ("A" "Custom agenda"
           ((tags-todo "*"
                       ((org-agenda-overriding-header "Priority projects\n")
      		      (org-agenda-block-separator nil)
                        (org-agenda-skip-function #'prot-org-agenda-include-priority-no-timestamp))
                       )
      	  (agenda "" ((org-agenda-overriding-header "\nPending scheduled tasks")
      		      (org-agenda-time-grid nil)
      		      (org-agenda-start-on-weekday nil)
      		      (org-agenda-span 1)
      		      (org-agenda-show-all-dates nil)
      		      (org-scheduled-past-days 365)
      		      ;; Exclude today's schedule items
      		      (org-scheduled-delay-days 1)
      		      (org-agenda-block-separator nil)
      		      (org-agenda-entry-types '(:scheduled))
      		      (org-agenda-skip-function #'(org-agenda-skip-entry-if 'todo 'done))
                        (org-agenda-day-face-function (lambda (date) 'org-agenda-date))
                        (org-agenda-format-date "")))
            (agenda ""
                    ((org-agenda-span 1)
                     (org-scheduled-past-days 0)
                     (org-agenda-block-separator nil)
                     (org-agenda-day-face-function (lambda (date) 'org-agenda-date))
    		   (org-deadline-warning-days 0)
                     (org-agenda-format-date "%A %-e %B %Y")
                     (org-agenda-overriding-header "\nToday's agenda\n")))
    	  (agenda "" ((org-agenda-overriding-header "\nNext five days\n")
                        (org-agenda-start-on-weekday nil)
                        (org-agenda-start-day "+1d")
                        (org-agenda-span 5)
                        (org-deadline-warning-days 0)
                        (org-agenda-block-separator nil)
                        (org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done))))
            (agenda "" ((org-agenda-overriding-header "\nUpcoming deadlines (+14d)\n")
                        (org-agenda-time-grid nil)
                        (org-agenda-start-on-weekday nil)
                        ;; We don't want to replicate the previous section's
                        ;; five days, so we start counting from the day after.
                        (org-agenda-start-day "+6d")
                        (org-agenda-span 14)
                        (org-agenda-show-all-dates nil)
                        (org-deadline-warning-days 0)
                        (org-agenda-block-separator nil)
                        (org-agenda-entry-types '(:deadline))
                        (org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done)))
                    )
          (tags-todo "*"
                       ((org-agenda-overriding-header "\nLow priorty tasks\n")
                        (org-agenda-block-separator nil)
                        (org-agenda-skip-function #'alt-prot-org-agenda-include-low-priority-no-timestamp)))))
  ;; Temporary agenda view to find orphaned tasks.
  ("D" "Debug"
   ((tags-todo "*"
               ((org-agenda-overriding-header "Orphaned tasks?\n")
                (org-agenda-skip-function #'alt-prot-org-agenda-include-priority-no-timestamp)))))
  ;; Default custom command replicated here.
  ("n" "Agenda and all TODOs"
   ((agenda "")
    (alltodo "")))))

  ;; This helper function is taken from Prot's config.
  (defun prot-org-agenda-include-priority-no-timestamp ()
    "Return nil if heading has a priority but no timestamp.
      Otherwise, return the buffer position from where the search should
      continue, per `org-agenda-skip-function'."
    (let ((point (point)))
      (if (and (eq (nth 3 (org-heading-components)) ?A)
    	     (not (org-get-deadline-time point))
    	     (not (org-get-scheduled-time point)))
          nil
        (line-beginning-position 2))))

  ;; A slight modification of the above to find any heading without a timestamp.
  (defun alt-prot-org-agenda-include-priority-no-timestamp ()
    "Return nil if heading has no timestamp.
      Otherwise, return the buffer position from where the search should
      continue, per `org-agenda-skip-function'."
    (let ((point (point)))
      (if (and (not (org-get-deadline-time point))
    	     (not (org-get-scheduled-time point)))
          nil
        (line-beginning-position 2))))


  (defun alt-prot-org-agenda-include-low-priority-no-timestamp ()
    "Return nil if heading has no timestamp and not priority A
      Otherwise, return the buffer position from where the search should
      continue, per `org-agenda-skip-function'."
    (let ((point (point)))
      (if (and (not (org-get-deadline-time point))
  	     (not (eq (nth 3 (org-heading-components)) ?A))
    	     (not (org-get-scheduled-time point)))
          nil
        (line-beginning-position 2))))

  (use-package olivetti
    :ensure t)

  (use-package markdown-mode
    :ensure t
    :mode ("\\.md\\'" . gfm-mode)
    :hook (markdown-mode . visual-line-mode))

  (use-package denote
    :ensure t
    :hook
    (dired-mode . denote-dired-mode)
    :config
    (denote-rename-buffer-mode 1)) 

  ;; Oddly, denote seems to lack a function to just open the notes directory.
  (defun dem-denote-open-denote-dir ()
    "Open the Denote directory."
    (interactive)
    (require 'denote)
    (dired denote-directory))

  ;; Prot written function to find a denote file
  (defun my-denote-find-file ()
    "Open a file in the variable `denote-directory'."
    (declare (interactive-only t))
    (interactive)
    (when-let* ((file (denote-file-prompt)))
      (find-file file)))

  (define-key global-map (kbd "C-c f") 'my-denote-find-file)

  (defun dem-disable-jinx ()
    "Disable Jinx in the current buffer."
    (jinx-mode -1))

  (use-package jinx
    :if dem-macos-p
    :ensure t
    :hook
    ((text-mode . jinx-mode)
     (ledger-mode . dem-disable-jinx))
    :bind
    (("M-$" . jinx-correct)
     ("C-M-$" . jinx-languages)
     ("M-n" . jinx-next)
     ("M-p" . jinx-previous)))

  (use-package pdf-tools
    :if dem-macos-p
    :ensure t
    :init
    (pdf-loader-install)

    :hook
    (pdf-view-mode . pdf-view-roll-minor-mode) ; smoother PDF scrolling

    :config
    (keymap-set pdf-view-mode-map "C-s" #'isearch-forward)
    (keymap-set pdf-view-mode-map "C-r" #'isearch-backward))

  (use-package org-pdftools
    :if dem-macos-p
    :ensure t
    :after (org pdf-tools)
    :hook
    (org-mode . org-pdftools-setup-link))

  (use-package org-roam
    :if dem-macos-p
    :ensure t
    :after org

    :custom
    (org-roam-directory
     (file-truename "~/Documents/org-roam")) ; default is ~/org-roam
    (org-roam-db-location
     (expand-file-name "org-roam.db" dem-var-directory))

    :bind
    (("C-c n l" . org-roam-buffer-toggle)
     ("C-c n f" . org-roam-node-find)
     ("C-c n i" . org-roam-node-insert))

    :config
    (setq org-roam-capture-templates
          '(("d" "default" plain "%?"
             :target
             (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                        "#+title: ${title}\n#+filetags: ")
             :unnarrowed t)
            ("r" "bibliography reference" plain "%?"
             :target
             (file+head "references/${citekey}.org"
                        "#+title: ${title}\n")
             :unnarrowed t)))

    (setq org-roam-node-display-template
          (concat "${title} "
                  (propertize "${tags}" 'face 'org-tag)))

    (org-roam-db-autosync-mode 1))

(use-package magit
  :ensure t
  :bind
  ("C-x g" . magit-status))

  (use-package transient
    :ensure nil
    :custom
    (transient-history-file
     (expand-file-name "transient/history.el" dem-var-directory))
    (transient-values-file
     (expand-file-name "transient/values.el" dem-var-directory))
    (transient-levels-file
     (expand-file-name "transient/levels.el" dem-var-directory)))

  (use-package project
    :ensure nil
    :init
    (setq project-list-file
  	(expand-file-name "projects.eld" dem-var-directory))
    
    :config
    (keymap-set project-prefix-map "m" #'magit-project-status)
    (add-to-list 'project-switch-commands
                 '(magit-project-status "Magit")
                 t))

  (use-package citar
   :ensure t
   :after org
   :demand t

   :custom
   (org-cite-global-bibliography
    '("~/Documents/Bibtex/My Library.bib"))
   (org-cite-csl-styles-dir
    (expand-file-name "~/Zotero/styles/"))

   (org-cite-insert-processor 'citar)
   (org-cite-follow-processor 'citar)
   (org-cite-activate-processor 'citar)

   (org-cite-export-processors
    '((t . (csl "american-medical-association.csl"))))

   (citar-bibliography org-cite-global-bibliography)

   :config
   (require 'citar-org)

   :bind
   (:map org-mode-map
         ("C-c C-b" . org-cite-insert)))

  (use-package citar-denote
    :ensure t
    :after (citar denote)
    :config
    (citar-denote-mode 1))

  (use-package consult
    :ensure t
    :bind
    (("M-g M-g" . consult-goto-line)
     ("C-x b" . consult-buffer)
     ("M-s r" . consult-ripgrep)
     ("C-s" . consult-line)))

  (use-package consult-denote
    :ensure t
    :after (consult denote)
    :config
    (consult-denote-mode 1))

  (use-package consult-notes
    :ensure t
    :custom
    (consult-notes-file-dir-sources
     '(("Org Roam" ?r "~/Documents/org-roam")
       ("Bibliographic References" ?b "~/Documents/org-roam/references")
       ("Denote" ?d "~/Documents/notes"))))

  (use-package ledger-mode
    :ensure t
    :custom
    (ledger-clear-whole-transactions 1)
    :hook
    (ledger-mode . ledger-flymake-enable)

    :mode
    (("\\.ledger\\'" . ledger-mode)
     ("\\.dat\\'" . ledger-mode)))

  (use-package corfu
    :ensure t
    :custom
    (corfu-auto t)
    (corfu-cycle t)
    :init
    (global-corfu-mode 1))

  ;; Objective-C and Java support are built in.
  (use-package cc-mode
    :ensure nil)

  ;; C# has built-in support in modern Emacs.
  (use-package csharp-mode
    :ensure nil)

  (use-package kotlin-mode
    :ensure t)

  (use-package swift-mode
    :ensure t) 

  (use-package eglot
    :ensure nil
    :config
    (add-to-list 'eglot-server-programs
  	       '(swift-mode . ("sourcekit-lsp"))))

  (use-package geiser
    :if dem-macos-p
    :ensure t)

  (use-package geiser-racket
    :if dem-macos-p
    :ensure t)

  ;; Define private variables that are updated
  ;; with real values in private.el.

  ;; Variables for Gmail.
  (defvar dem-mail-smtp-user nil)
  (defvar dem-mail-smtp-server nil)
  (defvar dem-mail-smtp-service nil)

  ;; Variables for EP Studios.
  (defvar dem-mail-epstudios-address nil)
  (defvar dem-mail-epstudios-smtp-user nil)
  (defvar dem-mail-epstudios-smtp-server nil)
  (defvar dem-mail-epstudios-smtp-service nil)

  ;; The gmi program is provided by Lieer and is for Gmail.
  (defvar dem-mail-gmi-program nil)
  (defvar dem-mail-gmail-directory nil)

  ;; The mbsync program is for my EP Studios mail.
  (defvar dem-mail-mbsync-program nil)
  (defvar dem-mail-epstudios-directory nil)
  (defvar dem-mail-epstudios-channel nil)

  (load (expand-file-name "private/private.el" user-emacs-directory)
      'noerror)

  (use-package smtpmail
    :if dem-macos-p
    :ensure nil
    :config
    (defun dem-mail-send ()
      "Send mail through the SMTP server appropriate for the From address."
      (let ((from (message-fetch-field "from")))
        (if (and from
                 (string-match-p
                  (regexp-quote dem-mail-epstudios-address)
                  from))
            ;; EP Studios / DreamHost
            (let ((smtpmail-smtp-server dem-mail-epstudios-smtp-server)
                  (smtpmail-smtp-service dem-mail-epstudios-smtp-service)
                  (smtpmail-smtp-user dem-mail-epstudios-smtp-user)
                  (smtpmail-stream-type 'starttls))
              (message-smtpmail-send-it))

          ;; Gmail
          (let ((smtpmail-smtp-server dem-mail-smtp-server)
                (smtpmail-smtp-service dem-mail-smtp-service)
                (smtpmail-smtp-user dem-mail-smtp-user)
                (smtpmail-stream-type 'starttls))
            (message-smtpmail-send-it)))))


      (setq send-mail-function #'smtpmail-send-it
        message-send-mail-function #'dem-mail-send
        smtpmail-servers-requiring-authorization
        "\\(?:smtp\\.gmail\\.com\\|smtp\\.dreamhost\\.com\\)"))

  (use-package notmuch
    :if dem-macos-p
    :ensure nil
    :config
    (setq notmuch-address-command 'internal
          notmuch-address-internal-completion '(sent nil)
          notmuch-fcc-dirs nil
  	notmuch-archive-tags '("-inbox"))

    (defun dem-notmuch-disable-corfu ()
      "Disable Corfu in Notmuch message composition buffers."
      (corfu-mode -1))

    (defun dem-notmuch-move-epstudios-trash ()
      "Move EP Studios messages tagged `trash' into its Trash Maildir.
  Messages already in Trash are ignored.  Files are given fresh
  Maildir names so mbsync recognizes them as new messages in Trash."
      (let* ((query
              "tag:trash and path:account.epstudios/** \
  and not folder:account.epstudios/Trash")
             (files
              (process-lines
               notmuch-command
               "search"
               "--output=files"
               query))
             (trash-directory
              (expand-file-name
               "Trash/cur/"
               dem-mail-epstudios-directory)))

        (make-directory trash-directory t)

        (dolist (file files)
  	(when (file-exists-p file)
            (let* ((flags
                    (if (string-match ":2,\\([^/]*\\)\\'" file)
                        (match-string 1 file)
                      ""))
  		 (new-name
                    (format "%d.%d.%d.%s:2,%s"
                            (truncate (* (float-time) 1000000))
                            (emacs-pid)
                            (random 1000000)
                            (system-name)
                            flags)))
              (rename-file
               file
               (expand-file-name new-name trash-directory)))))))

    (defun dem-notmuch-tree-trash-message ()
      "Trash the current message."
      (interactive)
      (notmuch-tree-tag '("+trash" "-inbox"))
      (dem-notmuch-move-epstudios-trash)
      (forward-line))

    (defun dem-notmuch-search-trash-thread ()
      "Trash the selected thread."
      (interactive)
      (notmuch-search-tag '("+trash" "-inbox"))
      (dem-notmuch-move-epstudios-trash)
      (notmuch-search-next-thread))

    (defun dem-notmuch-show-trash-message ()
      "Trash the current message."
      (interactive)
      (notmuch-show-tag '("+trash" "-inbox"))
      (dem-notmuch-move-epstudios-trash)
      (notmuch-show-next-open-message))

    (defun dem-notmuch-sync ()
      "Synchronize all mail accounts and refresh Notmuch."
      (interactive)
      (let ((buffer (get-buffer-create "*mail-sync*"))
            gmail-status
            epstudios-status
            notmuch-status)

        (with-current-buffer buffer
          (erase-buffer))

        (message "Syncing Gmail...")
        (let ((default-directory
               (expand-file-name dem-mail-gmail-directory)))
          (setq gmail-status
                (call-process
                 dem-mail-gmi-program nil buffer t "sync")))

        (message "Syncing EP Studios mail...")
        (setq epstudios-status
              (call-process
               dem-mail-mbsync-program nil buffer t
               dem-mail-epstudios-channel))

        (message "Updating Notmuch...")
        (setq notmuch-status
              (call-process
               notmuch-command nil buffer t "new"))

        (notmuch-refresh-this-buffer)

        (if (and (zerop gmail-status)
                 (zerop epstudios-status)
                 (zerop notmuch-status))
            (message "Mail synchronization complete")
          (message
           "Mail sync completed with errors; see *mail-sync*"))))

    (defun dem-mail-gmail-force-pull ()
      "Force a full lieer pull from Gmail, then update notmuch."
      (interactive)
      (let ((default-directory dem-mail-gmail-directory))
        (start-process-shell-command
         "gmi-force-pull"
         "*gmi-force-pull*"
         (format "%s pull -f && notmuch new"
                 (shell-quote-argument dem-mail-gmi-program)))))

    :hook
    (notmuch-message-mode-hook . dem-notmuch-disable-corfu)
    
    :bind
    (:map notmuch-show-mode-map
          ("d" . dem-notmuch-show-trash-message)
  	:map notmuch-search-mode-map
          ("d"  . dem-notmuch-search-trash-thread)
  	:map notmuch-tree-mode-map
          ("d" . dem-notmuch-tree-trash-message)
  	:map notmuch-common-keymap
          ("G" . dem-notmuch-sync)
  	:map notmuch-common-keymap
  	("C-c G" . dem-mail-gmail-force-pull)))

  (use-package ol-notmuch
    :if dem-macos-p
    :ensure t)
