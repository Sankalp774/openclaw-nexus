.PHONY: check snapshot status loop dashboard

check:
	bash -n scripts/snapshot.sh
	bash -n scripts/capture-loop.sh
	bash -n scripts/status.sh
	python3 -m py_compile skills/narzo-vision/scripts/describe_image.py
	test -f README.md
	test -f skills/narzo-vision/SKILL.md
	test -f dashboard/index.html
	test -f diagrams/nexus-overview.png

snapshot:
	./scripts/snapshot.sh

status:
	./scripts/status.sh

loop:
	./scripts/capture-loop.sh

dashboard:
	python3 -m http.server 8765 --directory dashboard
