;;; package --- All my packages and some configs
;;; Commentary:
;;  All lisp/ directory contains all the git submodules of all the packages
;;; Code:

;;set <pkg>-path variables for use in use-package load-path expressions
(cl-loop for file in (directory-files (concat user-emacs-directory "lisp/"))
	 for package = (file-name-sans-extension file)
	 unless (string-prefix-p "." file)
	 do (set
	     (intern (concat package "-path"))
	     (concat user-emacs-directory "lisp/" file)))

(add-to-list 'load-path (concat user-emacs-directory "lisp"))

(add-to-list 'load-path (concat user-emacs-directory "lisp/" "bend-mode/" "src/"))
(require 'bend-mode)

;; Note: ensure nil means package.el won't try to install the package ie ensuring the git submodule will be used

;;god-mode
(use-package god-mode
  :load-path god-mode-path
	:ensure nil
  :config
  (god-mode)
  (setq god-exempt-major-modes nil)
  (setq god-exempt-predicates nil)
  (defun my-god-mode-update-cursor-type ()
    (setq cursor-type (if (or god-local-mode buffer-read-only) 'box 'bar)))
  (add-hook 'post-command-hook #'my-god-mode-update-cursor-type)
  (god-mode))

;; the search and replace you deserve
(use-package visual-regexp)

(use-package vertico
  :load-path vertico-path
	:ensure nil
  :config
  (vertico-mode)
  (setq vertico-cycle t))

(load (expand-file-name "extensions/vertico-sort.el" vertico-path))
(setq vertico-sort-function 'vertico-sort-history-length-alpha)

(use-package savehist
  :config
  (savehist-mode))

;;dired
(defun dired-find-file-other-window-cond ()
	(interactive)
	(if (and (> (length (window-list)) 1) (not (file-directory-p (dired-get-file-for-visit))))
			(dired-find-file-other-window)
		(dired-find-file)))

(use-package dired
	:config
	:ensure nil
	(setq dired-dwim-target t)
	:bind (
				 :map dired-mode-map
							("<return>" . dired-find-file-other-window-cond)))

;;syntax checker
(use-package flycheck
  :load-path flycheck-path
  :ensure nil
  :config (global-flycheck-mode))

(use-package company
	:load-path company-mode-path
	:ensure nil
	:demand t
	:config
	(add-hook 'after-init-hook 'global-company-mode)
	(setq company-idle-delay 0)
	:custom
	search only in same-mode buffers
	(company-dabbrev-other-buffers t)
	(company-dabbrev-code-other-buffers t)
	Start completion after 2 letters
	(company-minimum-prefix-length 3)
	no company mode in shell and eshell
	(company-global-modes '(not eshell-mode shell-mode))
	use company with text and programming modes
	:hook ((text-mode . company-mode)
				 (prog-mode . company-mode))
	)

;;eglot bro it's eglot
;;eglot is built in
(use-package eglot
  :ensure t
	:ensure nil
  )

;;git for a /g/entlemen
(use-package magit
  :load-path magit-path
	:ensure nil
	:config (setq magit-define-global-key-bindings 'recommended)
  :ensure t)

;; Treesitter setup
(when (treesit-available-p) ;; treesitter might not be available
    (use-package treesit
      :load-path elisp-tree-sitter-path
      :config
      (setq treesit-language-source-alist
	    '((c "https://github.com/tree-sitter/tree-sitter-c.git")
	      (bash "https://github.com/tree-sitter/tree-sitter-bash")
	      (cmake "https://github.com/uyha/tree-sitter-cmake")
	      (css "https://github.com/tree-sitter/tree-sitter-css")
	      (elisp "https://github.com/Wilfred/tree-sitter-elisp")
	      (go "https://github.com/tree-sitter/tree-sitter-go")
	      (gomod "https://github.com/camdencheek/tree-sitter-go-mod")
	      (dockerfile "https://github.com/camdencheek/tree-sitter-dockerfile")
	      (html "https://github.com/tree-sitter/tree-sitter-html")
	      (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "master" "src")
	      (json "https://github.com/tree-sitter/tree-sitter-json")
	      (make "https://github.com/alemuller/tree-sitter-make")
	      (markdown "https://github.com/ikatyang/tree-sitter-markdown")
	      (python "https://github.com/tree-sitter/tree-sitter-python")
	      (toml "https://github.com/tree-sitter/tree-sitter-toml")
	      (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
	      (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
	      (yaml "https://github.com/ikatyang/tree-sitter-yaml"))))
    )

;;org mode with feminine sensibilities
(use-package org-modern
  :load-path org-modern-path
	:ensure nil
  :config
  (add-hook 'org-mode-hook #'org-modern-mode)
  (add-hook 'org-agenda-finalize-hook #'org-modern-agenda))

;; emacs built in folding
;; TODO: check out integration with imenu
(use-package outline
  :config
  (setq outline-minor-mode-cycle t))

;; whitebox
(load-file (concat user-emacs-directory "lisp/whitebox.el"))
(load-file (concat user-emacs-directory "lisp/odin-mode.el"))

;; combobulate
(use-package combobulate
	:ensure nil
  :load-path combobulate-path
  :hook ((prog-mode . combobulate-mode)))

;; tempel -- reuse snippets
(use-package tempel
	:ensure nil
	:load-path tempel-path)

(use-package multiple-cursors
	:ensure nil
	:load-path multiple-cursors-path)

(use-package dumb-jump
  :ensure nil
  :load-path dump-jump-path
  :custom
  (dumb-jump-prefer-searcher 'rg)
  :config
  (add-hook 'xref-backend-functions #'dumb-jump-xref-activate)
	(setq
	 xref-show-definitions-function #'xref-show-definitions-completing-read
   xref-show-xrefs-function       #'xref-show-definitions-completing-read))

(use-package gptel
  :load-path gptel-path
  :ensure nil
  :config
  (gptel-make-deepseek "DeepSeek"
    :key "sk-1bfc109bae56477b9ad2475b8f5f6d50"
    :stream t)
	
  (setq gptel-backend (cdr (assoc "DeepSeek" gptel--known-backends)))
  (setq gptel-model 'deepseek-reasoner) ; Or 'deepseek-reasoner for R1
	)

(use-package slime
  :ensure nil
  :load-path slime-path
  :commands (slime slime-connect)
	:init
	(show-paren-mode 1)
	(add-to-list 'load-path (concat user-emacs-directory "lisp" "slime" "contrib"))
  :config
	(setq inferior-lisp-program "sbcl")
  (slime-setup '(slime-fancy slime-repl slime-coalton))
	(setq lisp-lambda-list-keyword-parameter-alignment t
      lisp-lambda-list-keyword-alignment t
      lisp-align-keywords-in-calls t)
	(put 'make-instance 'common-lisp-indent-function 1)
	(setq slime-lisp-implementations
				'((sbcl ("sbcl") :coding-system utf-8-unix)))
	(add-to-list 'auto-mode-alist '("\\.ct$" . lisp-mode)))

(use-package nael
	:ensure nil
	:load-path nael-path)

(provide 'packages)
;;; packages.el ends here
