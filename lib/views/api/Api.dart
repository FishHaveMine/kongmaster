/*
 * @Author: FishHaveMine 751174479@qq.com
 * @Date: 2023-03-17 16:24:51
 * @LastEditors: FishHaveMine 751174479@qq.com
 * @LastEditTime: 2023-10-18 10:32:14
 * @FilePath: /kong_matser/lib/views/api/Api.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
class Api {
  static const String BASE_URL = 'https://kongtech.midea.com/';
  static const String FILECENTER_URL = 'https://kongtech.midea.com/';

  static const String PHONECODE = '/api_doc/mk-developer/message';
  static const String LOBINBYPHONE = '/api_doc/mk-authentication/loginByPhone';
  static const String LOGINOUT = '/api_doc/mk-authentication/loginOut';

  static const String PROJECTLIST = '/api_doc/mk-developer/project/page';

  static const String FILELIST = '/api_doc/mk-filesystem/fileAuth/ddsOfficialConfigs';

  static const String FILEDOWN = '/api_doc/mk-filesystem/file/download';

  static const String FILEUP = '/api_doc/mk-filesystem/file/uploadConfig';

  static const String FILEDELETE = '/api_doc/mk-filesystem/file/delete';
}
