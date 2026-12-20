# k-crypto-keychain

K0337 · 系统凭据存储 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

系统凭据存储抽象，按 service/account 隔离作用域并执行锁定保护，读取凭据前校验解锁状态与完整性标签，释放时清零。

## 架构与安装

根门面 [`crypto_keychain.k`](crypto_keychain.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import crypto_keychain;`：

```sh
k add kense-labs/k-crypto-keychain --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](crypto_keychain.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖解锁/锁定状态、service/account 匹配、缺失条目与空名称拒绝共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
