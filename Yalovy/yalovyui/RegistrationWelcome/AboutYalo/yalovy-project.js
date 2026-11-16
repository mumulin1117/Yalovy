/* Project-specific display defaults. API environments and bridge protocols stay native-owned. */
window.YalovyProject = Object.freeze({
  journal: Object.freeze({
    // #warning 【新项目接入】展示缓存：新项目核对命名空间；同一已发布 App 保留此键，避免丢失已有展示账户恢复信息。
    accountStorageKey: 'yalovy.registration.account.v1',
    // #warning 【新项目接入】A 页面：核对实际主页路由、Vue 根节点和 Pinia store ID；store 字段/方法不同还需适配 yalovy-journal-session.js。
    homePath: '/pages/home/index',
    appRootID: 'app',
    piniaStoreID: 'common-template',
    // #warning 【新项目接入】示例档案：核对目标项目已有 seed 邮箱；此值仅保护原档案，不用于认证或创建后台账户。
    seedAccountEmail: 'amy@pet.com',
    // #warning 【新项目接入】默认展示：核对姓名、用户名、头像路径和初始展示值；保持当前项目数值，不作为服务端余额或支付依据。
    defaultDisplayName: 'Pet Keeper',
    anonymousUsernamePrefix: 'petkeeper_',
    defaultAvatarURL: './yalovy-content/pet-keepers/coco-golden-portrait.png',
    registeredInitialTokens: 120,
    anonymousInitialTokens: 0
  })
});
