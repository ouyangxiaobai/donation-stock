import com.coderman.system.util.MD5Utils;
class DemoAccount {
 public static void main(String[] args) {
  String salt=java.util.UUID.randomUUID().toString().replace("-","");
  String password=System.getenv("DEMO_PASSWORD");
  if(password==null || password.length()<12)throw new IllegalArgumentException("Set DEMO_PASSWORD (12+ chars)");
  System.out.println("INSERT INTO tb_user(id,username,nickname,status,create_time,type,department_id,salt,password) VALUES(1,'demo_admin','演示管理员',1,NOW(),0,1,'"+salt+"','"+MD5Utils.md5Encryption(password,salt)+"');");
 }
}
