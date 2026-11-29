{
  runCommand,
  statix,
  self,
}:
runCommand "statix-run-${self.rev or "00000000"}" {} ''
  set -o pipefail
  cd ${self}
  ${statix}/bin/statix check | tee $out
''
