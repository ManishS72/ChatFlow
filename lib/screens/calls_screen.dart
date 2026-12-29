import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

class CallScreen extends StatefulWidget {
  final String userName;
  final String callId;

  CallScreen({super.key, required this.userName, required this.callId});

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  RtcEngine? engine;

  bool isMuted = false;
  bool isSpeakerOn = true;
  bool isCallEnded = false;
  bool isInitializing = true;

  String callStatus = 'Connecting...';

  Color backgroundColor = Color(0xFF0B102B);
  Color cardColor = Color(0xFF171D40);
  Color primaryColor = Color(0xFF7C4DFF);

  // Replace with your actual Agora App ID.
  String agoraAppId = 'YOUR_AGORA_APP_ID';

  // Configure token according to your Agora project.
  String agoraToken = '';

  @override
  void initState() {
    super.initState();
    initializeCall();
  }

  // INITIALIZE CALL
  Future<void> initializeCall() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('User is not logged in');
      }

      DocumentSnapshot callDoc = await FirebaseFirestore.instance
          .collection('calls')
          .doc(widget.callId)
          .get();

      if (!callDoc.exists) {
        throw Exception('Call request not found');
      }

      Map<String, dynamic> callData = callDoc.data() as Map<String, dynamic>;

      if (callData['status'] == 'ended' || callData['status'] == 'rejected') {
        throw Exception('Call is no longer available');
      }

      if (agoraAppId == 'YOUR_AGORA_APP_ID' || agoraAppId.isEmpty) {
        throw Exception('Please configure your Agora App ID');
      }

      PermissionStatus permission = await Permission.microphone.request();

      if (!permission.isGranted) {
        throw Exception('Microphone permission denied');
      }

      RtcEngine rtcEngine = createAgoraRtcEngine();

      engine = rtcEngine;

      await rtcEngine.initialize(
        RtcEngineContext(
          appId: agoraAppId,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );

      await rtcEngine.enableAudio();

      await rtcEngine.setEnableSpeakerphone(isSpeakerOn);

      rtcEngine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            if (!mounted) return;

            setState(() {
              isInitializing = false;
              callStatus = 'Waiting for other person...';
            });
          },

          onUserJoined: (connection, remoteUid, elapsed) {
            if (!mounted) return;

            setState(() {
              callStatus = 'Connected';
            });
          },

          onUserOffline: (connection, remoteUid, reason) {
            if (!mounted) return;

            setState(() {
              callStatus = 'Other person disconnected';
            });
          },

          onError: (err, msg) {
            if (!mounted) return;

            setState(() {
              isInitializing = false;
              callStatus = 'Call error: $msg';
            });
          },
        ),
      );

      await rtcEngine.joinChannel(
        token: agoraToken,
        channelId: widget.callId,
        uid: 0,
        options: ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
          publishCameraTrack: false,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isInitializing = false;
        callStatus = 'Unable to connect';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Call failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // MUTE / UNMUTE
  Future<void> toggleMute() async {
    RtcEngine? rtcEngine = engine;

    if (rtcEngine == null || isCallEnded) return;

    bool newValue = !isMuted;

    try {
      await rtcEngine.muteLocalAudioStream(newValue);

      if (mounted) {
        setState(() {
          isMuted = newValue;
        });
      }
    } catch (e) {
      debugPrint('Mute error: $e');
    }
  }

  // SPEAKER ON / OFF
  Future<void> toggleSpeaker() async {
    RtcEngine? rtcEngine = engine;

    if (rtcEngine == null || isCallEnded) return;

    bool newValue = !isSpeakerOn;

    try {
      await rtcEngine.setEnableSpeakerphone(newValue);

      if (mounted) {
        setState(() {
          isSpeakerOn = newValue;
        });
      }
    } catch (e) {
      debugPrint('Speaker error: $e');
    }
  }

  // END CALL
  Future<void> endCall() async {
    if (isCallEnded) return;

    isCallEnded = true;

    try {
      User? user = FirebaseAuth.instance.currentUser;

      await engine?.leaveChannel();
      await engine?.release();

      engine = null;

      if (user != null) {
        await FirebaseFirestore.instance
            .collection('calls')
            .doc(widget.callId)
            .set({
              'status': 'ended',
              'endedBy': user.uid,
              'endedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('End call error: $e');
    }

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    if (!isCallEnded) {
      RtcEngine? rtcEngine = engine;
      engine = null;

      if (rtcEngine != null) {
        unawaited(() async {
          try {
            await rtcEngine.leaveChannel();
          } catch (e) {
            debugPrint('Leave channel error: $e');
          }

          try {
            await rtcEngine.release();
          } catch (e) {
            debugPrint('Release error: $e');
          }
        }());
      }
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 60),

            Text(
              'ChatFlow Voice Call',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),

            Spacer(),

            CircleAvatar(
              radius: 75,
              backgroundColor: cardColor,
              child: CircleAvatar(
                radius: 65,
                backgroundColor: primaryColor,
                child: Text(
                  widget.userName.isNotEmpty
                      ? widget.userName[0].toUpperCase()
                      : 'U',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 55,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            SizedBox(height: 30),

            Text(
              widget.userName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 15),

            Text(
              callStatus,
              style: TextStyle(color: Colors.white60, fontSize: 16),
              textAlign: TextAlign.center,
            ),

            if (isInitializing)
              Padding(
                padding: EdgeInsets.only(top: 20),
                child: CircularProgressIndicator(color: primaryColor),
              ),

            Spacer(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                callControl(
                  icon: isMuted ? Icons.mic_off : Icons.mic,
                  label: isMuted ? 'Unmute' : 'Mute',
                  active: isMuted,
                  onTap: toggleMute,
                ),

                callControl(
                  icon: isSpeakerOn ? Icons.volume_up : Icons.headphones,
                  label: isSpeakerOn ? 'Speaker On' : 'Speaker Off',
                  active: isSpeakerOn,
                  onTap: toggleSpeaker,
                ),
              ],
            ),

            SizedBox(height: 50),

            GestureDetector(
              onTap: endCall,
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.call_end, color: Colors.white, size: 35),
              ),
            ),

            SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  // CALL CONTROL BUTTON
  Widget callControl({
    required IconData icon,
    required String label,
    required bool active,
    required Future<void> Function() onTap,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: active ? primaryColor : cardColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),

        SizedBox(height: 10),

        Text(label, style: TextStyle(color: Colors.white70)),
      ],
    );
  }
}
