# 疫情物资捐赠管理系统 · 一张单据的两条库存变化

[99源码网项目介绍](https://ym.maptoface.com/archives/56841) · Spring Boot 2.2.4、MyBatis、Shiro、Vue 2、Element UI、MySQL

系统把物资来源、入库单、入库明细和当前库存分开记录。管理员可以登记来源、维护分类、审核入库、查询库存和管理出库。本仓库提供精简演示菜单，用一个只有两种收纳箱的案例复现入库过程。

## 先看实验结果

| 时间点 | 入库单 DEMO-IN-001 | 透明箱 BOX-A | 折叠箱 BOX-B | 库存合计 |
|---|---|---:|---:|---:|
| 导入示例后 | 审核中 | 10 | 尚无库存行 | 10 |
| 首次审核通过 | 已入库 | 14 | 3 | 17 |
| 串行再次提交审核 | 状态错误，原单仍已入库 | 14 | 3 | 17 |

测试库没有真实捐赠者、联系方式、健康记录或历史账号。物资编号和数量仅用于演示。

## 本地启动

建议在隔离环境使用 JDK 17、Maven 3.9、MySQL 5.7、Node 22 和 npm。根目录执行以下 PowerShell 命令。使用仅能访问新建空库 yqwz 的本地数据库账号，设置 DB_USER、DB_PASSWORD 环境变量。后端默认绑定 127.0.0.1 的 8989 端口。

~~~powershell
mvn -DskipTests package
jar xf xinguan-web/target/xinguan-web-0.0.1-SNAPSHOT.jar BOOT-INF/lib
$env:DEMO_PASSWORD = [guid]::NewGuid().ToString("N")
java "-Dfile.encoding=UTF-8" -cp "BOOT-INF/lib/*" DemoAccount.java
~~~

最后一步调用项目自带的密码处理方法，输出一条仅供本地使用的 INSERT。在仓库根目录打开 MySQL 客户端，选中新建的 yqwz 数据库，按顺序执行以下脚本，再执行刚才生成的 INSERT。请勿把输出提交到仓库。

~~~sql
SOURCE schema.sql
SOURCE demo.sql
~~~

在本机终端查看 $env:DEMO_PASSWORD 的值并保管好临时口令。执行以下命令启动后端。

~~~powershell
java -jar xinguan-web/target/xinguan-web-0.0.1-SNAPSHOT.jar
~~~

另开终端启动前端。旧版 Webpack 需要兼容参数，仅对当前构建终端设置。

~~~powershell
cd ui
npm ci --legacy-peer-deps --ignore-scripts
$env:NODE_OPTIONS = "--openssl-legacy-provider"
npm run serve
~~~

打开终端显示的本地地址，通常是 http://localhost:8080/ 。登录名为 demo_admin，口令为本地生成的值。若接口连接失败，核对 ui/src/main.js 的地址和后端端口。若登录失败，检查用户初始化语句是否已执行、数据库连接和部门记录是否正常。

![登录页](docs/login.png)

## 从来源到库存

在物资来源中找到模拟捐赠站。入库单通过 supplier_id 关联来源。

![模拟来源](docs/supplier.png)

打开库存查询。两种物资都已建档，但只有透明箱有一条库存记录。查询使用物资编号连接物资表和库存表。

![审核前库存](docs/before.png)

进入捐赠入库，把默认的「已入库」改成「待审核」，点击「查询」。打开 DEMO-IN-001 的明细，两行数量分别是 4 和 3。初次进入列表看不到这张单时，优先检查筛选状态。

![审核中的七件物资](docs/pending.png)

点击「通过」并确认。回到已入库列表，同一单号的状态从 2 变为 0。

![审核完成](docs/approved.png)

刷新库存。透明箱从 10 增加至 14，折叠箱新增一条数量为 3 的库存记录。

![审核后的两种库存](docs/after.png)

## 用 SQL 复核

~~~sql
SELECT h.in_num, h.status, h.product_number AS declared,
       SUM(d.product_number) AS detailed
FROM biz_in_stock h JOIN biz_in_stock_info d ON h.in_num = d.in_num
WHERE h.in_num = 'DEMO-IN-001'
GROUP BY h.in_num, h.status, h.product_number;

SELECT p.p_num, p.name, s.stock
FROM biz_product p LEFT JOIN biz_product_stock s ON p.p_num = s.p_num
WHERE p.p_num IN ('BOX-A','BOX-B') ORDER BY p.p_num;
~~~

第一个查询核对单头总数与明细之和，第二个查询用左连接保留尚未产生库存记录的物资。对应代码为 xinguan-business 模块的 InStockServiceImpl.publish 和 xinguan-web 的 ProductStockMapper.xml。审核接口是 PUT /business/inStock/publish/{id}，需要登录和审核权限。

## 验证边界与许可

本地完成 Maven 打包、Vue 生产构建、空库初始化、登录接口、列表读取和两次串行审核。运行图来自本地构建页面，测试时将请求转到隔离后端。未验证并发审核、完整出库、开发服务器代理及外部文件存储。演示环境未启用 FastDFS、实时地图、音乐和 IP 位置库。不要直接部署到公网。

保留 Xinguan 项目 com.coderman 包名及原代码署名。MIT 适用于 99源码网自有部分，第三方代码及组件按各自许可使用。官网其他服务不包含在仓库内。

