# Piper HTTP server with pinned voices; GPU via ort-webgpu on aarch64, CPU elsewhere
{
  lib,
  stdenv,
  callPackage,
  python3,
  piper-tts,
  fetchurl,
  linkFarm,
  writeShellApplication,
}:
let
  # the WebGPU EP wheel is aarch64-only
  gpu = stdenv.hostPlatform.isAarch64;
  python =
    if gpu then python3.override { packageOverrides = callPackage ../ort-webgpu { }; } else python3;
  piper =
    (piper-tts.override {
      python3Packages = python.pkgs;
      withTrain = false;
      withJapanese = false;
      withAlignment = false;
    }).overridePythonAttrs
      { doCheck = false; };
  env = python.withPackages (
    p: [ (p.toPythonModule piper) ] ++ lib.optional gpu p.onnxruntime-ep-webgpu
  );

  voice =
    path: onnx: json:
    let
      url = "https://huggingface.co/rhasspy/piper-voices/resolve/7d1912925c997866f80a3948d2122926c87a6058/${path}";
    in
    [
      {
        name = "${baseNameOf path}.onnx";
        path = fetchurl {
          url = "${url}.onnx";
          hash = onnx;
        };
      }
      {
        name = "${baseNameOf path}.onnx.json";
        path = fetchurl {
          url = "${url}.onnx.json";
          hash = json;
        };
      }
    ];
  voices = linkFarm "piper-voices" (
    voice "ru/ru_RU/denis/medium/ru_RU-denis-medium"
      "sha256-h5vDZcsU0TgOP17WBEFizPVMmfYWGHFWm3+DCuw86EE="
      "sha256-WJG5RYCuc5qM3F0XWR22gAMz+FFk0TWZrKiTiD2Zues="
    ++
      voice "en/en_US/ryan/high/en_US-ryan-high" "sha256-s5kNdgbhg+yNv7pwpGBwdPFi3hoMQS4BgNH/YLsVTso="
        "sha256-xtO5jwgxXLS+vw1J1Q/E/0kbUDxkuUDNPVyihUO0gBE="
  );
in
writeShellApplication {
  name = "piper-server";
  text = ''exec ${env}/bin/python -m piper.http_server --data-dir ${voices} "$@"'';
}
