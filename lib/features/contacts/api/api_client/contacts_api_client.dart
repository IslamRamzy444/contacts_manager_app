import 'package:contacts_manager_app/core/api_end_points/api_end_points.dart';
import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

part 'contacts_api_client.g.dart';

@singleton
@RestApi()
abstract class ContactsApiClient {
  @factoryMethod
  factory ContactsApiClient(Dio dio) = _ContactsApiClient;

  @GET(ApiEndPoints.users)
  Future<GetContactsResponse> getContacts(
    @Query('limit') int limit,
    @Query('skip') int skip,
  );

  @GET(ApiEndPoints.searchUsers)
  Future<GetContactsResponse> searchContacts(
    @Query('q') String query,
    @Query('limit') int limit,
    @Query('skip') int skip,
  );

  @GET(ApiEndPoints.userById)
  Future<UserDto> getContactById(@Path('id') int id);

  /// dummyjson answers 200 with the user flagged `isDeleted` but does not
  /// actually remove it, so the answer body is not used.
  @DELETE(ApiEndPoints.userById)
  Future<void> deleteContact(@Path('id') int id);
  @POST(ApiEndPoints.addUser)
  Future<UserDto> createContact(@Body() Map<String, dynamic> body);
  @PATCH(ApiEndPoints.userById)
  Future<UserDto> updateContact(@Path('id') int id, @Body() Map<String, dynamic> body);
}
