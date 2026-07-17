.PHONY: install uninstall

install:
	@chmod +x install.sh uninstall.sh
	@./install.sh

uninstall:
	@chmod +x uninstall.sh
	@./uninstall.sh
