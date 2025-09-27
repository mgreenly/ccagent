.PHONY: image install

image:
	docker build -t ccagent --build-arg CACHEBUST=$(date +%s) .

install:
	mkdir -p ~/.local/bin
	cp ccagent ~/.local/bin/
