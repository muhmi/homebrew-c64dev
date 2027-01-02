.PHONY: bump test
bump:
	python3 bin/bump.py $(SHA)

test:
	python3 bin/bump.py --check-docs
	python3 -m unittest bin/test_bump.py
	HOMEBREW_NO_AUTO_UPDATE=1 brew ruby bin/test_requirement.rb
