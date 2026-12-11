;; -*- lexical-binding: t; -*-

;; package management
(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
			 ("gnu" . "https://elpa.gnu.org/packages/")))
(package-initialize)

(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))
(require 'use-package)
(setq use-package-always-ensure t)

;; evil mode
(use-package evil
	     :init
	     (setq evil-want-integration t)
	     (setq evil-want-keybinding nil)
	     :config
	     (evil-mode 1))

(use-package evil-collection
	     :after evil
	     :config
	     (evil-collection-init))

;; dired
(use-package dired
  :ensure nil
  :commands (dired dired-jump)
  :config
  (evil-collection-define-key 'normal 'dired-mode-map
    " " nil))

;; magit
(use-package magit :ensure t)

;; tramp
(with-eval-after-load 'tramp
  (tramp-set-completion-function
   "ssh"
   '((tramp-parse-sconfig "~/.ssh/config")
     (tramp-parse-sconfig "~/.ssh/config.local"))))

;; terminal
(use-package vterm
  :commands vterm)

;; startup buffer
(setq initial-scratch-message nil)
(add-hook 'server-after-make-frame-hook
	  (lambda()
	    (when (display-graphic-p)
	      (my/vterm-new))))

;; theme
(use-package doom-themes
  :ensure t
  :config
  (setq doom-themes-enable-bold t
	doom-themes-enable-italic t)
  (load-theme 'doom-one t)
  (doom-themes-visual-bell-config)
  (doom-themes-org-config))

;; visual elements
(scroll-bar-mode -1)
(tool-bar-mode -1)
(menu-bar-mode -1)
(fringe-mode 0)

;; which key
(use-package which-key
  :config
  (which-key-mode))

;; UI Completion
(use-package vertico
  :init (vertico-mode))
(use-package consult)

;; UI Hide
(use-package consult
  :config
  (setq consult-buffer-filter
	(append consult-buffer-filter
		'("\\`\\*scratch\\*\\'"
		  "\\`\\*Messages\\*\\'"
		  "\\`\\*Async-native-compile-log\\*\\'"))))

(setq switch-to-prev-buffer-skip-regexp
      "\\`\\*\\(scratch\\|Messages\\|Async-native-compile-log\\)\\*\\'")

;; skip confirmation for buffers with running processes
(setq kill-buffer-query-functions
      (delq 'process-kill-buffer-query-function
	    kill-buffer-query-functions))

;; remove backup files
(setq make-backup-files nil)

;; variables
(defvar my/vterm-cd-presets
  '(("system" . "/data/system")
    ("finance" . "/data/finance")
    ("projects" . "/data/workspace/projects")
    ("challenger" . "/data/workspace/projects/challenger")
    ("tmp" . "/tmp")
    ))

;; functions
(defun my/vterm-new ()
  "open a new instance of vterm"
  (interactive)
  (let ((current-prefix-arg '(4)))
    (call-interactively 'vterm)))

(defun my/vterm-split-right ()
  "open a new instance of vterm and split it to the right"
  (interactive)
  (select-window (split-window-right))
  (my/vterm-new))

(defun my/vterm-split-below ()
  "open a new instance of vterm and split it below"
  (interactive)
  (select-window (split-window-below))
  (my/vterm-new))

(defun my/vterm-cd (dir)
  (interactive
   (list (let* ((choices (mapcar (lambda (pair)
				   (format "%s -> %s" (car pair) (cdr pair)))
				 my/vterm-cd-presets))
		(picked (completing-read "vterm cd target: " choices nil nil)))
	   (if (string-match " -> \\(.+\\)\\'" picked)
	       (match-string 1 picked)
	     picked))))
  (unless (derived-mode-p 'vterm-mode)
    (user-error "Current buffer is not a vterm buffer"))
  (let ((expanded-dir (expand-file-name dir)))
    (vterm-send-string (format "cd %s" (shell-quote-argument expanded-dir)) t)
    (vterm-send-return))
  (when-let* ((win (get-buffer-window (current-buffer))))
    (select-window win)))

(defun my/vterm-cd-preset (key)
  (let ((dir (alist-get key my/vterm-cd-presets nil nil #'string=)))
    (unless dir
      (user-error "No vterm cd preset for key %S" key))
    (my/vterm-cd dir)))

(defun my/kill-buffer ()
  "kill-buffer with filtered buffers"
  (interactive)
  (let* ((hidden '("*scratch*" "*Messages*" "*Async-native-compile-log*"))
	 (names (seq-remove
		 (lambda (n) (or (member n hidden)
				 (string-prefix-p " " n)))
		 (mapcar #'buffer-name (buffer-list)))))
    (kill-buffer (completing-read "Kill buffer: " names nil t))))

(defun my/kill-all-buffers ()
  "kill all buffers and colapse windows."
  (interactive)
  (mapc 'kill-buffer (buffer-list))
  (delete-other-windows))

(defun my/vterm-cwd ()
  "get the directory of current vterm buffer"
  (let ((proc (get-buffer-process (current-buffer))))
    (when proc
      (file-name-as-directory
       (file-truename (format "/proc/%d/cwd" (process-id proc)))))))

(defun my/find-file-here ()
  "find-file with current directory"
  (interactive)
  (let ((default-directory
	 (or (and (derived-mode-p 'vterm-mode) (my/vterm-cwd))
	     default-directory)))
	(call-interactively 'find-file)))

(defun my/magit-here ()
  "magit here in current vterm directory"
  (interactive)
  (let ((default-directory
	 (or (and (derived-mode-p 'vterm-mode) (my/vterm-cwd))
		  default-directory)))
	(call-interactively 'magit)))


;; keybinding
(use-package general
  :config
  (general-create-definer my-leader-def
    :keymaps 'override
    :states '(normal visual motion insert emacs)
    :prefix "SPC"
    :non-normal-prefix "C-SPC")

  (my-leader-def
    ;; files
    "f" '(:ignore t :which-key "files")
    "f f" 'my/find-file-here
    "f s" 'save-buffer

    ;; buffers
    "b" '(:ignore t :which-key "buffers")
    "b b" 'consult-buffer
    "b k" 'my/kill-buffer
    "b c" 'kill-current-buffer
    "b d" 'kill-buffer-and-window
    "b x" 'my/kill-all-buffers
    "b n" 'next-buffer
    "b p" 'previous-buffer
    "b r" 'rename-buffer

    ;; open
    "o" '(:ignore t :which-key "open")
    "o t" 'vterm
    "o n" 'my/vterm-new
    "o v" 'my/vterm-split-right
    "o h" 'my/vterm-split-below
    "o m" 'my/magit-here

    ;; windows
    "w" '(:ignore t :which-key "windows")
    "w v" 'split-window-right
    "w s" 'split-window-below
    "w c" 'evil-window-delete
    "w h" 'evil-window-left
    "w j" 'evil-window-down
    "w k" 'evil-window-up
    "w l" 'evil-window-right

    ;; movement
    "m" '(:ignore t :which-key "movement")
    "m c" #'my/vterm-cd
    "m s" (lambda () (interactive) (my/vterm-cd-preset "system"))
    "m f" (lambda () (interactive) (my/vterm-cd-preset "finance"))
    "m p p" (lambda () (interactive) (my/vterm-cd-preset "projects"))
    "m p c" (lambda () (interactive) (my/vterm-cd-preset "challenger"))
    ))
