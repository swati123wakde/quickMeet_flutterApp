import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/strings.dart';
import '../constants/colors.dart';
import '../models/user_model.dart';
import '../widgets/user_avatar.dart';

class VideoCallScreen extends StatefulWidget {
  final User user;

  const VideoCallScreen({super.key, required this.user});

  static const routeName = '/video-call';

  @override
  _VideoCallScreenState createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
   late  RtcEngine? _engine;
  bool _isJoined = false;
  bool _isMuted = false;
  bool _isVideoEnabled = true;
  bool _isFrontCamera = true;
  int? _remoteUid;
  bool _isLoading = true;
  bool _isPreviewStarted = false;
  String _callStatus = 'Initializing camera...';

  @override
  void initState() {
    super.initState();
    _initEngine();
  }

  Future<void> _initEngine() async {
    try {
      // Request camera and microphone permissions
      await _requestPermissions();

      _engine = createAgoraRtcEngine();
      await _engine?.initialize(const RtcEngineContext(
        appId: 'd79f356b8afa421fb78213c5bd105be8',
      ));

      _setupEventHandlers();
      await _enableVideo();
      await _startPreview(); // Start camera preview immediately
      await _joinChannel();

    } catch (e) {
      setState(() {
        _callStatus = 'Error initializing: $e';
        print("_callStatus $e");
        _isLoading = false;
      });
    }
  }

  Future<void> _requestPermissions() async {
    await Permission.microphone.request();
    await Permission.camera.request();

    // Check if permissions are granted
    if (await Permission.camera.isDenied || await Permission.microphone.isDenied) {
      throw Exception('Camera and microphone permissions are required');
    }
  }

  void _setupEventHandlers() {
    _engine?.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          print('Joined channel successfully');
          setState(() {
            _isJoined = true;
            _isLoading = false;
            _callStatus = 'Waiting for ${widget.user.name} to join...';
          });
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          print('Remote user joined: $remoteUid');
          setState(() {
            _remoteUid = remoteUid;
            _callStatus = 'Connected to ${widget.user.name}';
          });
        },
        onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
          print('Remote user left: $remoteUid');
          setState(() {
            _remoteUid = null;
            _callStatus = '${widget.user.name} left the call';
          });
        },
        onError: (ErrorCodeType errorCode, String message) {
          print('Agora Error: $errorCode, $message');
          setState(() {
            _callStatus = 'Error: $message';
            _isLoading = false;
          });
        },
        onFirstRemoteVideoFrame: (RtcConnection connection, int remoteUid, int width, int height, int elapsed) {
          print('First remote video frame received');
        },
      ),
    );
  }

  Future<void> _enableVideo() async {
    await _engine?.enableVideo();

    // Set video encoder configuration for better performance
    await _engine?.setVideoEncoderConfiguration(
      const VideoEncoderConfiguration(
        dimensions: VideoDimensions(width: 640, height: 360),
        frameRate: 15,
        bitrate: 0,
      ),
    );
  }

  Future<void> _startPreview() async {
    try {
      await _engine?.startPreview();
      setState(() {
        _isPreviewStarted = true;
        _callStatus = 'Camera started. Joining channel...';
      });
    } catch (e) {
      print('Error starting preview: $e');
      setState(() {
        _callStatus = 'Error starting camera: $e';
      });
    }
  }

  Future<void> _joinChannel() async {
    try {
      // Generate a unique channel name that both users will use
      // In real app, both users should use the same channel name
      String channelName = 'quickmeet_channel_${widget.user.id}';
      // String channelName = 'quickmeet_channel_123' ;

      await _engine?.joinChannel(
        token: "", // Use your token if required
        channelId: channelName,
        uid: 0, // Let Agora assign a UID
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
      );
    } catch (e) {
      print('Error joining channel: $e');
      setState(() {
        _callStatus = 'Error joining: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _leaveChannel() async {
    try {
      await _engine?.leaveChannel();
      setState(() {
        _isJoined = false;
        _remoteUid = null;
        _callStatus = 'Call ended';
      });

      // Navigate back after a short delay
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    } catch (e) {
      print('Error leaving channel: $e');
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _engine?.muteLocalAudioStream(_isMuted);
  }

  void _toggleVideo() {
    setState(() {
      _isVideoEnabled = !_isVideoEnabled;
    });
    _engine?.muteLocalVideoStream(!_isVideoEnabled);
  }

  void _switchCamera() {
    try {
      _engine?.switchCamera();
      setState(() {
        _isFrontCamera = !_isFrontCamera;
      });
      print('Camera switched to: ${_isFrontCamera ? 'Front' : 'Back'}');
    } catch (e) {
      print('Error switching camera: $e');
    }
  }

  void _endCall() {
    _leaveChannel();
  }

  @override
  void dispose() {
    _engine?.leaveChannel();
    _engine?.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Remote Video (Main View)
            if (_remoteUid != null)
              AgoraVideoView(
                controller: VideoViewController.remote(
                  rtcEngine: _engine!,
                  canvas: VideoCanvas(uid: _remoteUid),
                  connection: const RtcConnection(),
                ),
              )
            else
            // Waiting for remote user or connecting
              Container(
                color: AppColors.background,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      UserAvatar(
                        imageUrl: widget.user.avatar,
                        size: 120,
                        isOnline: widget.user.isOnline,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        widget.user.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _callStatus,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          fontFamily: 'Inter',
                        ),
                      ),
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.only(top: 20),
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            // Local Video Preview (Always show when camera is available)
            if (_isPreviewStarted && _isVideoEnabled)
              Positioned(
                top: 50,
                right: 20,
                child: Container(
                  width: 120,
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: AgoraVideoView(
                      controller: VideoViewController(
                        rtcEngine: _engine!,
                        canvas: const VideoCanvas(uid: 0),
                      ),
                    ),
                  ),
                ),
              ),

            // Camera Off Indicator
            if (!_isVideoEnabled && _isPreviewStarted)
              Positioned(
                top: 50,
                right: 20,
                child: Container(
                  width: 120,
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.warning, width: 2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.videocam_off,
                        color: AppColors.warning,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Camera Off',
                        style: TextStyle(
                          color: AppColors.warning,
                          fontSize: 12,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Call Controls
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Mute/Unmute
                  _CallControlButton(
                    icon: _isMuted ? Icons.mic_off : Icons.mic,
                    text: _isMuted ? AppStrings.unmute : AppStrings.mute,
                    backgroundColor: _isMuted ? AppColors.error : Colors.white24,
                    onPressed: _toggleMute,
                  ),

                  // End Call
                  _CallControlButton(
                    icon: Icons.call_end,
                    text: AppStrings.endCall,
                    backgroundColor: AppColors.error,
                    onPressed: _endCall,
                  ),

                  // Video On/Off
                  _CallControlButton(
                    icon: _isVideoEnabled ? Icons.videocam : Icons.videocam_off,
                    text: _isVideoEnabled ? AppStrings.cameraOff : AppStrings.cameraOn,
                    backgroundColor: _isVideoEnabled ? Colors.white24 : AppColors.warning,
                    onPressed: _toggleVideo,
                  ),

                  // Switch Camera
                  _CallControlButton(
                    icon: Icons.cameraswitch,
                    text: AppStrings.switchCamera,
                    backgroundColor: Colors.white24,
                    onPressed: _switchCamera,
                    isActive: _isVideoEnabled, // Only show as active when camera is on
                  ),
                ],
              ),
            ),

            // Top Info Bar
            Positioned(
              top: 20,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'QuickMeet • ${widget.user.name}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_isFrontCamera)
                      const Icon(
                        Icons.camera_front,
                        color: Colors.white,
                        size: 16,
                      )
                    else
                      const Icon(
                        Icons.camera_rear,
                        color: Colors.white,
                        size: 16,
                      ),
                  ],
                ),
              ),
            ),

            // Debug Info (optional - remove in production)
            if (_isPreviewStarted)
              Positioned(
                top: 80,
                left: 20,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Camera: ${_isFrontCamera ? 'Front' : 'Back'}\n'
                        'Status: ${_remoteUid != null ? 'Connected' : 'Waiting'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color backgroundColor;
  final VoidCallback onPressed;
  final bool isActive;

  const _CallControlButton({
    required this.icon,
    required this.text,
    required this.backgroundColor,
    required this.onPressed,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(
              icon,
              color: isActive ? Colors.white : Colors.grey,
            ),
            onPressed: isActive ? onPressed : null,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey,
            fontSize: 12,
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}