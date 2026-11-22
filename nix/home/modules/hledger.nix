{ pkgs, ... }:
{
  home.packages = [ pkgs.hledger ];

  home.sessionVariables = {
    LEDGER_FILE = "/data/finance/journal.hledger";
  };
}