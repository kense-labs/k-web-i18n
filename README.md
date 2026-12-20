# k-web-i18n

K0459 · 语言协商 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 4647 / HTTP Accept-Language 语言协商：按 q 权重选择精确匹配或主语言子标签回退，空/无匹配时回落默认语言。

## 架构与安装

根门面 [`web_i18n.k`](web_i18n.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import web_i18n;`：

```sh
k add kense-labs/k-web-i18n --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](web_i18n.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：精确区域匹配、主语回退、q 权重排序、q=0 排除与默认语言回落组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
