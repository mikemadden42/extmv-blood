.PHONY: all test check lint clean

all: extmv

extmv: main.blood package.blood
	blood build -o extmv

test: extmv
	blood test
	bash tests/run.sh ./extmv

check:
	blood check
	blood lint

clean:
	rm -f extmv
