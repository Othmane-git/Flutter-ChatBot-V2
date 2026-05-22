import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:tp5_flutter_chatbot_bloc/bloc/chat.bot.bloc.dart';

class ChatBotPage extends StatelessWidget {
  TextEditingController queryController = TextEditingController();
  ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        title: Text(
          "Chat bot",
          style: TextStyle(color: Theme.of(context).tabBarTheme.indicatorColor),
        ),
      ),

      body: Column(
        children: [
          BlocBuilder<ChatBotBloc,ChatBotState>(
            builder: (context,state) {
              if (state is ChatBotPendingState) {
                return CircularProgressIndicator();
              } else if (state is ChatBotErrorState) {
                return Column(
                  children: [
                    Text("${state.errorMessage}",style: TextStyle(color: Colors.red)),
                    ElevatedButton(onPressed: (){
                      ChatBotEvent lastevent = context.read<ChatBotBloc>().lastevent;

                      context.read<ChatBotBloc>().add(lastevent);
                    }, child: Text("Retry"))
                  ],
                );
              }else if (state is ChatBotSuccessState || state is ChatBotInitialState) {
                return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView.builder(
                controller: scrollController,
                itemCount: state.messages.length,
                itemBuilder: (context, index) {
                  bool isUser = state.messages[index].type == "user";

                  return Column(
                    children: [
                      ListTile(
                        trailing: isUser?Icon(Icons.person):null,
                        leading: isUser?null:Icon(Icons.support_agent),
                        title: Row(
                          children: [
                            SizedBox(width: isUser?100:0),
                            Expanded(
                              child: Container(
                                color: isUser ? Colors.teal : Colors.grey,
                                padding: EdgeInsets.all(10),
                                child: Text(
                                  state.messages[index].message,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).tabBarTheme.indicatorColor,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: isUser?0:100),
                          ],
                        ),
                      ),
                      Divider(height: 1),
                    ],
                  );
                },
              ),
            ),
          );
              } else {
                return Container();
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: queryController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                          width: 1,
                          color: Theme.of(context).primaryColor,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),

                IconButton(
                  onPressed: () {
                    String query = queryController.text;

                    context.read<ChatBotBloc>().add(AskLLMEvent(query: query));

                    queryController.text = "";
                  },

                  icon: Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
