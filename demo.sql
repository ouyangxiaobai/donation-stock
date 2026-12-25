INSERT INTO tb_department(id,name,phone,create_time) VALUES(1,'演示仓库','0000',NOW());
INSERT INTO tb_menu(id,parent_id,menu_name,url,icon,type,order_num,create_time,available,open) VALUES
(1,0,'物资管理',NULL,'el-icon-box','0',1,NOW(),1,1),
(2,1,'捐赠入库','/business/product/in-stocks','el-icon-document','0',1,NOW(),1,0),
(3,1,'库存查询','/business/product/stocks','el-icon-data-analysis','0',2,NOW(),1,0),
(4,1,'物资来源','/business/product/suppliers','el-icon-office-building','0',3,NOW(),1,0);
INSERT INTO biz_supplier(id,name,address,contact,sort,create_time) VALUES(1,'模拟捐赠站','演示区','志愿者甲',1,NOW());
INSERT INTO biz_product_category(id,name,pid,sort,create_time) VALUES(1,'日用品',0,1,NOW()),(2,'收纳用品',1,1,NOW()),(3,'收纳箱',2,1,NOW());
INSERT INTO biz_product(id,p_num,name,model,unit,sort,create_time,one_category_id,two_category_id,three_category_id,status) VALUES
(1,'BOX-A','透明收纳箱','30L','个',1,NOW(),1,2,3,1),
(2,'BOX-B','折叠收纳箱','50L','个',2,NOW(),1,2,3,1);
INSERT INTO biz_product_stock(id,p_num,stock) VALUES(1,'BOX-A',10);
INSERT INTO biz_in_stock(id,in_num,type,operator,create_time,product_number,supplier_id,remark,status) VALUES(1,'DEMO-IN-001',1,'演示管理员',NOW(),7,1,'两种收纳箱',2);
INSERT INTO biz_in_stock_info(id,in_num,p_num,product_number,create_time) VALUES(1,'DEMO-IN-001','BOX-A',4,NOW()),(2,'DEMO-IN-001','BOX-B',3,NOW());
