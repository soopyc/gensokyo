let
  key = name: builtins.readFile ./creds/sops/.keys/${name};

  # maintainers
  age.soopyc_yk0 = key "s_19302295";
  age.soopyc_yk1 = key "s_13901056";
  age.soopyc_yk2 = key "s_19302432";

  # hosts
  age.youmu = key "youmu";
  age.koumakan = key "koumakan";
  age.satori = key "satori";
  age.renko = key "renko";
  age.kita = key "kita";
  age.nijika = key "nijika";
  # age.seika = "age1xddzsq2u5up0wm664u6q2us7dwy4qcx72kclj8dtsvvmkk98g9gs27kl8d";
  # age.bocchi = "age1kdctxllje2rw3kwpzell0rt6t7mruc3h3j5zfjelnpmahchjlaqs9v9vm9";
  # age.ryo = "age1tdatk0rrr6uf89g5vpq96wjcjcetkrs6yadkxv47v76q8qhtva2sn7tun2";

  deploy = {
    age.patchy-ci = key "d_patchy-1797569041";
  };

  everything = [
    {
      age = builtins.attrValues age;
    }
  ];

  mkHost =
    name: identities:
    assert builtins.typeOf identities == "list";
    {
      path_regex = "creds/sops/${name}/.*";
      key_groups = [
        {
          age = [
            # admin
            age.soopyc_yk0
            age.soopyc_yk1
            age.soopyc_yk2
          ]
          ++ [ age.${name} ]
          ++ identities;
        }
      ];
    };
in
{
  # remember to run `just utils update-sops-config` and `sops updatekeys` after editing.
  creation_rules = [
    {
      path_regex = "creds/sops/global/.*";
      key_groups = everything;
    }

    (mkHost "youmu" [ ])
    (mkHost "koumakan" [ ])
    (mkHost "satori" [ ])
    (mkHost "renko" [ ])
    (mkHost "kita" [ ])
    (mkHost "nijika" [ ])
    # (mkHost "seika" [ ])

    # deployment stuff, separate from most everything else.
    {
      path_regex = ".deploy.env";
      key_groups = [
        {
          age = [
            age.soopyc_yk0
            age.soopyc_yk1
            age.soopyc_yk2

            deploy.age.patchy-ci
          ];
        }
      ];
    }
  ];
}
