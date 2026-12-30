{ project, fmt, ... }:
{
  inherit (project) package;
  formatting = fmt.config.build.check ../.;
}
// (project.checks or { })
