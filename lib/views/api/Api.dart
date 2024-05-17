/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-03-17 16:24:51
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2024-03-08 11:10:17
 * @FilePath: /kong_matser/lib/views/api/Api.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
class Api {
  static const String KONGHOST = 'kongtech.midea.com';

  static const String BASE_URL = 'https://$KONGHOST/';
  static const String FILECENTER_URL = 'https://$KONGHOST/';

  static const String PHONECODE = '/api_doc/mk-developer/message';

  static const String LOBINB = '/api_doc/mk-authentication/login';
  static const String REGISTER = '/api_doc/mk-user/user/register';

  static const String LOBINBYPHONE = '/api_doc/mk-authentication/loginByPhone';

  static const String RESETPW = '/api_doc/mk-user/user/resetForBBS';
  static const String LOGINOUT = '/api_doc/mk-authentication/loginOut';

  static const String PROJECTLIST = '/api_doc/mk-developer/project/page';

  static const String USERFILELIST = '/api_doc/mk-filesystem/file/files';
  
  static const String FILELIST = '/api_doc/mk-filesystem/fileAuth/ddsOfficialConfigs';

  static const String FILEDOWN = '/api_doc/mk-filesystem/file/download';

  static const String FILEUP = '/api_doc/mk-filesystem/file/uploadConfig';

  static const String FILEDELETE = '/api_doc/mk-filesystem/file/delete';

  static const String APPSTATUS ='/api_doc/mk-filesystem/file/fileDetails?fileId=393';

  static const String APPDOWN ='/files/kongcube2/Guide/262/Kong_Master.apk';

  static const String ADDDSDevice ='/api_doc/mk-developer/project/addDDSDevice';
}
