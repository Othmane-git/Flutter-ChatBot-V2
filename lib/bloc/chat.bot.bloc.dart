import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tp5_flutter_chatbot_bloc/model/chat.bot.model.dart';
import 'package:tp5_flutter_chatbot_bloc/repository/chat.bot.repository.dart';

abstract class ChatBotEvent {}

class AskLLMEvent extends ChatBotEvent{
  final String query;

  AskLLMEvent({required this.query});
}

abstract class ChatBotState {
  final List<Message> messages;

  ChatBotState({required this.messages});
}

class ChatBotPendingState extends ChatBotState {
  ChatBotPendingState({required super.messages});
}

class ChatBotSuccessState extends ChatBotState {
  ChatBotSuccessState({required super.messages});
}

class ChatBotErrorState extends ChatBotState {
  final String errorMessage;

  ChatBotErrorState({required super.messages,required this.errorMessage});
}

class ChatBotInitialState extends ChatBotState {
  ChatBotInitialState():super(messages: []);
}

class ChatBotBloc extends Bloc<ChatBotEvent,ChatBotState> {
  final ChatBotRepository chatBotRepository = new ChatBotRepository();
  late ChatBotEvent lastevent;

  ChatBotBloc():super(ChatBotInitialState()){
    on((AskLLMEvent event, emit) async {
      print("AskLLMEvent occured");

      lastevent = event;

      List<Message> currentMessages = state.messages;
      emit(ChatBotPendingState(messages: state.messages));
      currentMessages.add(Message(message: event.query, type: "user"));

      try {
        Message responseMessage = await chatBotRepository.askLargeLanguageModelGPT(
        event.query,
      );

      currentMessages.add(responseMessage);

      emit(ChatBotSuccessState(messages: currentMessages));

      } catch(err){
        print(err);
        emit(ChatBotErrorState(messages: state.messages, errorMessage: err.toString()));
      }
      
    });
}
}