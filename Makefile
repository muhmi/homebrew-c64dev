.PHONY: bump test
bump:
	python3 bin/bump.py $(SHA)

test:
	python3 -m unittest bin/test_bump.py
