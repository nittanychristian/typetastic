dev:
    elm-live src/Main.elm --dir=src --start-page=index.html -- --output=src/elm.js

build:
    elm make src/Main.elm --optimize --output=src/elm.js

check: build
    elm-test
    node --check src/bridge.js
    node --check scripts/serve.mjs
    treefmt --fail-on-change

browser-test: build
    node tests/browser.mjs

serve: build
    node scripts/serve.mjs
