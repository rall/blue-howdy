Feature: Use Howdy for sudo/polkit and to unlock the GDM lock screen

  Background:
    Given I am logged in to a fresh blue-howdy image

    Scenario: Enable Howdy authentication
      When I run 'ujust howdy-enable'
      And I reboot
      Then the PAM config for sudo should contain 'pam_howdy.so'
      And the PAM config for the display manager should not contain 'pam_howdy.so'
      And the PAM config for the lock screen should contain 'pam_howdy.so'
      And the PAM config for the lock screen should contain 'howdy-session-gate'
      And the PAM config should be syntactically correct

    Scenario: The session gate skips Howdy when the user has no session
      Then the session gate should refuse user 'nobody'

    Scenario: Disable Howdy authentication
      When I run 'ujust howdy-enable'
      And I reboot
      And I run 'ujust howdy-disable'
      Then the PAM config for sudo should not contain 'pam_howdy.so'
      And the PAM config for the display manager should not contain 'pam_howdy.so'
      And the PAM config for the lock screen should not contain 'pam_howdy.so'
      And the PAM config should be syntactically correct
