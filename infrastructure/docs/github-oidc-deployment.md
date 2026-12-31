# GitHub Actions配備ロールのOIDC境界

配備元は`yurinoki57/heat-chronicle`の`release/prod`です。main統合と本番配備を分けます。

- issuer: `https://token.actions.githubusercontent.com`
- audience: `sts.amazonaws.com`（`StringEquals`）
- subject: `repo:yurinoki57@60064536/heat-chronicle@1519315710:ref:refs/heads/release/prod`（`StringEquals`）
- action: `sts:AssumeRoleWithWebIdentity`

Deploy Backend / Deploy Frontendの手動実行でも`release/prod`を指定します。
main・feature・tag・PR・environmentのsubjectは許可しません。
同じbranch上のworkflowは区別しないため、release/prodの更新権限も管理します。
[GitHubのsubject形式](https://docs.github.com/en/actions/reference/security/oidc)を参照してください。
所有者・repository名・environment・subject形式の変更時はGitHub設定とIAMを同時に照合し、wildcardで回避しません。
mockテストはprincipal/action/audience/subjectと非許可subjectを確認し、実OIDCや配備を代替しません。
本番変更は全体planの生成policyと全差分をレビュー・承認し、実IAM・subject設定・ref契約・差分なしを確認します。
配備を伴わない検証でworkflowを試しに実行しません。

## 所有者のログイン名を変更する場合

AWSでは上記のaudとsubに加えて、同じステートメントでGitHubの
`repository_id` と `repository_owner_id` をそれぞれ `StringEquals` で照合します。
[Amazon IAMのGitHub用条件キー](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_iam-condition-keys.html)
の数値IDを文字列として固定し、旧名を別のアカウントが取得しても一致しないようにします。
所有権の移転やリポジトリの再作成は別の変更です。IDの不一致を自動追従しません。

### 切替前

1. 配備を止め、GitHub Actionsを経由しない管理経路で既存stateを参照できることを確認します。
   下記のURLには現在の所有者名を指定します。リポジトリIDと所有者IDをprodの信頼条件と照合し、
   `sub_claim_prefix` と `use_immutable_subject: true`を確認します。subject形式が異なる場合は切替を中断します。
2. 現名のまま[SOPS入力と保存planの手順](./sops-encryption-guide.md)で全体planを作り、
   配備元の4条件と差分がないことを確認します。
   ID条件を確認できるまで旧名を解放しません。

```sh
gh api "repos/$OWNER/heat-chronicle" --jq '{repo:.id, owner:.owner.id, name:.full_name}'
gh api "repos/$OWNER/heat-chronicle/actions/oidc/customization/sub"
```

### 切替と復旧

1. 改名後、上記を新名で再実行します。IDが同一で、prefixが両IDを含む新名に切り替わったことを確認します。
   旧名と新名の同時許可は行いません。新名の反映までは配備できません。
2. AWS prodの `github_repository`（所有者名/heat-chronicle）とGitHub rootの
   `github_owner`（所有者名のみ）を揃えます。SOPS入力、変数の既定値、入力例、テスト、
   この文書と公開リンクを照合し、手元の平文tfvarsにも古い上書きがないか確認します。
3. 両rootの全体planを確認します。AWSはsubの所有者部分だけを変更し、GitHub側で
   既存資源の再作成を求められたら適用しません。承認後に反映し、IAMの4条件と両rootの無差分を確認します。
   実認証は次の承認済み配備で確認します。
4. 認証できない場合は配備を止めたまま、独立した管理経路でID、prefix、ref、IAMと入力を再照合します。
   改名後は解放済みの旧名を復活させず、確認できた現名で修正planを作り、承認後に適用します。
