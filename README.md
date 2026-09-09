# ssh-config-composer

Compose an OpenSSH client config from ordered JSON host fragments.

The include list lives in `config/hosts.json`. Each fragment is a JSON array with one host object per line. Fragments render in the order listed, and duplicate aliases stop the build.

```sh
bin/ssh-config-build --out ~/.ssh/config.generated
```

Check without writing:

```sh
bin/ssh-config-build --check
```

Run the tests with `bash tests/test_build.sh`.
