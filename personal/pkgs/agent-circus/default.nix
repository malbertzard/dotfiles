{
  lib,
  python314Packages,
  fetchurl,
}:

python314Packages.buildPythonApplication rec {
  pname = "agent-circus";
  version = "0.1.0";
  pyproject = true;

  # PyPI normalizes the project name to agent_circus in the artifact filename.
  src = fetchurl {
    url = "https://files.pythonhosted.org/packages/0c/83/23cbf57c9894a1f275d5d65dae3afbaa53a8432b772566469234a72f7889/agent_circus-${version}.tar.gz";
    sha256 = "0xhx13hjx9pxw4jm7185prvvk0b91mdsqlkii75by0500rq2di1w";
  };

  build-system = with python314Packages; [ hatchling ];

  dependencies = with python314Packages; [
    docker
    pygithub
    tomli-w
    typer
  ];

  # Integration tests expect a live Docker/Podman daemon.
  doCheck = false;

  # nixpkgs python314Packages.pygithub is 2.8.1; circus asks for >=2.9.1.
  # Runtime API we use is fine on 2.8.x.
  dontCheckRuntimeDeps = true;

  pythonImportsCheck = [ "agent_circus" ];

  meta = {
    description = "Run AI coding agents in isolated Docker or Podman containers";
    homepage = "https://github.com/Embedded-Focus/agent-circus";
    changelog = "https://github.com/Embedded-Focus/agent-circus/releases";
    license = lib.licenses.mit;
    mainProgram = "agent-circus";
    platforms = lib.platforms.linux;
  };
}
