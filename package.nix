{
  lib,
  buildPythonPackage,
  fetchPypi,
  rustPlatform,
  nix-update-script,
  aiohttp,
  anyio,
  click,
  distro,
  httpx,
  httpx-aiohttp,
  numpy,
  orjson,
  protobuf,
  pydantic,
  pyqwest,
  rich,
  sniffio,
  tiktoken,
  torch,
  transformers,
  typing-extensions,
  zstandard,
}:

buildPythonPackage (finalAttrs: {
  pname = "tinker";
  version = "0.43.0";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-eaFHsqz7wgVUI1SQ4Jn+i6Gijb7B0iCD8f88ZmGJ4Kg=";
  };

  cargoRoot = "native";
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;
    hash = "sha256-0uUo/6CFyv/5ExQfGBtxzbTIEWil3Ewl6ATA4RzMfR4=";
  };

  nativeBuildInputs = with rustPlatform; [
    cargoSetupHook
    maturinBuildHook
  ];

  dependencies = [
    anyio
    click
    distro
    httpx
    numpy
    orjson
    protobuf
    pydantic
    pyqwest
    rich
    sniffio
    tiktoken
    transformers
    typing-extensions
    zstandard
  ]
  ++ httpx.optional-dependencies.http2;

  optional-dependencies = {
    aiohttp = [
      aiohttp
      httpx-aiohttp
    ];
    torch = [ torch ];
  };

  pythonImportsCheck = [
    "tinker"
    "tinker._native"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Official Thinking Machines Tinker CLI and Python SDK";
    homepage = "https://thinkingmachines.ai/tinker";
    changelog = "https://tinker-docs.thinkingmachines.ai/changelog/sdk/";
    license = lib.licenses.asl20;
    mainProgram = "tinker";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
