<?php
defined('BASEPATH') OR exit('No direct script access allowed');

class ApiController extends CI_Controller {

	public function __construct(){
		parent::__construct();
		// error_reporting(E_ALL);
		// ini_set('display_errors', 1);
	}

	public function SignUp(){
	    // error_reporting(E_ALL);
		// ini_set('display_errors', 1);
		$fname 		= trim($this->input->post('fname'));
		$lname		= trim($this->input->post('lname'));
		$email		= trim($this->input->post('email'));
		$password	= trim($this->input->post('password'));
		$password2	= trim($this->input->post('password2'));
		$latitude	= trim($this->input->post('latitude'));
		$longitude	= trim($this->input->post('longitude'));

		if($password === $password2){
			$where = array('email'=>$email);
			$exist = $this->api_model->checkExists('user', $where);
			if(!$exist){
				$data = array(
					'name'		=> ucwords($fname).' '.ucwords($lname),
					'email'		=> $email,
					'password'	=> md5($password),
					'spass'		=> $password,
					'latitude'	=> $latitude,
					'longitude'	=> $longitude,
				);
				$save = $this->api_model->SaveData('user', $data);
				if($save){
					$user_data = $this->api_model->SelectField('user', $where, '*')->row();
					// Store user data in cookies
					$cookie_data = array(
						'user_id' => $user_data->id,
						'username' => $user_data->name,
						'email' => $user_data->email
					);

					$this->input->set_cookie('user_data', json_encode($cookie_data), time() + (86400 * 5)); // Cookie for 5 days
					$this->session->set_userdata('user_data', $user_data);

    				$message = '<!DOCTYPE html>
                                <html>
                                <head>
                                    <meta charset="UTF-8">
                                    <title>Welcome Back to ASG</title>
                                </head>
                                <body style="font-family: Arial, sans-serif; color: #333333; margin: 0; padding: 0; background-color: #f9f9f9;">
                                    <div class="email-container" style="width: 100%; max-width: 600px; margin: 0 auto; background-color: #ffffff; padding: 20px; border-radius: 8px; box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);">
                                        <div class="header" style="text-align: center; font-size: 24px; color: #4CAF50;">
                                            Welcome to ASG Event & Ledger Management Panel
                                        </div>
                                        <div class="content" style="font-size: 16px; line-height: 1.6; color: #333333;">
                                            <p>Hi there,</p>
                                            <p>Welcome to the ASG Event & Ledger Management Panel! We are thrilled to have you on board.</p>
                                            <p>Now you can easily manage your events, keep track of ledgers, and access all the tools you need to stay organized.</p>
                                            <p>We are available on mobile app : <a href="'.base_url('asg-app.apk').'" download>Download Now</a></p>
                                            <p>If you have any questions or need assistance, feel free to reach out to our support team. We are here to help!</p>
                                        </div>
                                        <div class="footer" style="text-align: center; font-size: 14px; color: #888888; padding-top: 20px;">
                                            <p>Thank you for choosing ASG!</p>
                                            <p>&copy; 2024 ASG Event & Ledger Management</p>
                                        </div>
                                    </div>
                                </body>
                                </html>';
    				$this->email->from('info@aniketgolhar.in', 'ASG Notification');
    				$this->email->to($email); 
    				$this->email->subject('Welcome to ASG');
    				$this->email->message($message);
    				$this->email->send();
				
					$array = array(
						'status' => '1',
						'message' => 'Registration Successful'
					);
				}else{
					$array = array(
						'status' => '0',
						'message' => 'Server issue!'
					);
				}
			}else{
				$array = array(
					'status' => '0',
					'message' => 'Duplicate Email Found!'
				);
			}
		}else{
			$array = array(
				'status' => false,
				'message' => 'Confirm Password Wrong!'
			);
		}

		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function LoginUser(){
	    // error_reporting(E_ALL);
		// ini_set('display_errors', 1);
		$email = $this->input->post('email');
		$password = $this->input->post('password');

		$where = array('email'=>$email);
		if ($this->api_model->checkExists('user', $where)) {
			// User authenticated, retrieve user data
			$user_data = $this->api_model->SelectField('user', $where, '*')->row();

			if(md5($password) == $user_data->password){
				// Store user data in cookies
				$cookie_data = array(
					'user_id' => $user_data->id,
					'username' => $user_data->name,
					'email' => $user_data->email
				);

				$this->input->set_cookie('user_data', json_encode($cookie_data), time() + (86400 * 5)); // Cookie for 5 days
				$this->session->set_userdata('user_data', $user_data);

				// Return success response
				$response = array(
					'status' => true,
					'message' => 'Login successful',
				);
			}else{
				$response = array(
					'status' => false,
					'message' => 'Wrong Password'
				);
			}
		} else {
			$response = array(
				'status' => false,
				'message' => 'Invalid Email'
			);
		}

		// Send JSON response
		$this->output->set_content_type('application/json')->set_output(json_encode($response));

	}

	public function Logout(){
		$this->session->sess_destroy();
		delete_cookie('user_data');
		redirect(base_url());
	}

	public function UpdateProfile(){
		$user_id 	= $this->session->userdata('user_data')->id;
		$uname 		= trim($this->input->post('uname'));
		$umobile 	= trim($this->input->post('umobile'));
		$udob 		= trim($this->input->post('udob'));
		$uaddress 	= trim($this->input->post('uaddress'));
		$ustate 	= trim($this->input->post('ustate'));
		$ucity 		= trim($this->input->post('ucity'));
		$upincode 	= trim($this->input->post('upincode'));
		$ulatitude 	= trim($this->input->post('ulatitude'));
		$ulongitude = trim($this->input->post('ulongitude'));
		$umonthlimit= trim($this->input->post('umonthlimit'));

		$data = array(
			'name'			=> ucwords($uname),
			'mobile'		=> $umobile,
			'dob'			=> $udob,
			'address'		=> $uaddress,
			'state'			=> $ustate,
			'city'			=> $ucity,
			'pincode'		=> $upincode,
			'latitude'		=> $ulatitude,
			'longitude'		=> $ulongitude,
			'month_limit'	=> $umonthlimit,
		);
		$where = array('id' => $user_id);
		$save = $this->api_model->SaveData('user', $data, $where);
		if($save){
			$user_data = $this->api_model->SelectField('user', $where, '*')->row();
			$this->session->set_userdata('user_data', $user_data);
			$array = array(
				'status' => '1',
				'message' => 'Information updated'
			);
		}else{
			$array = array(
				'status' => '0',
				'message' => 'Server issue'
			);
		}
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function UpdatePassword(){
		$user_id 	= $this->session->userdata('user_data')->id;
		$uoldpass 	= trim($this->input->post('uoldpass'));
		$unewpass 	= trim($this->input->post('unewpass'));
		$unewpass2 	= trim($this->input->post('unewpass2'));

		if($unewpass === $unewpass2){
			if($uoldpass == $this->session->userdata('user_data')->spass){
				$data = array(
					'password'	=> md5($unewpass),
					'spass'		=> $unewpass,
				);
				$where = array('id' => $user_id);
				$save = $this->api_model->SaveData('user', $data, $where);
				if($save){
					$user_data = $this->api_model->SelectField('user', $where, '*')->row();
					$this->session->set_userdata('user_data', $user_data);
					$array = array(
						'status' => '1',
						'message' => 'Information updated'
					);
				}else{
					$array = array(
						'status' => '0',
						'message' => 'Server issue'
					);
				}
			}else{
				$array = array(
					'status' => '0',
					'message' => 'Old password wrong'
				);
			}
		}else{
			$array = array(
				'status' => '0',
				'message' => 'Confirm password wrong'
			);
		}
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function UpdateProfileImage(){
		$user_id 	= $this->session->userdata('user_data')->id;
		if($_FILES['profile_image']['name'] != '' ){					
			$config['upload_path']= 'assets/Profile';
			$config['allowed_types'] = 'jpg|jpeg|png|gif|JPG|JPEG|PNG';
			$config['max_size'] = 5120;
			$config['file_name'] = md5(date("Ymdhis").$user_id);
			$this->load->library('upload', $config);
			$profile = "";
			if (!$this->upload->do_upload('profile_image')){
				$error = array('error' => $this->upload->display_errors());
				$array = array(
					'status' => false,
					'message' => $error['error']
				);
			}else{
				$profile = $this->upload->data(); 
				$imageurl = 'assets/Profile/'.$profile['file_name'];
				$data = array('profile'	=> $imageurl);
				$where = array('id' => $user_id);
				$save = $this->api_model->SaveData('user', $data, $where);
				if($save){
					$user_data = $this->api_model->SelectField('user', $where, '*')->row();
					$this->session->set_userdata('user_data', $user_data);
					$array = array(
						'status' => true,
						'message' => 'Profile updated'
					);
				}else{
					$array = array(
						'status' => false,
						'message' => 'Server issue'
					);
				}
			}
		}else{
			$array = array(
				'status' => false,
				'message' => 'Choose image before upload'
			);
		}
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function SaveBACT(){
		$Title 		= trim($this->input->post('baTitle'));
		$Date		= trim($this->input->post('baDate'));
		$Description= trim($this->input->post('baDescription'));
		$Repeat		= trim($this->input->post('baRepeat'));
		$Type		= trim($this->input->post('baType'));
		$user_id 	= $this->session->userdata('user_data')->id;

		$where = array('title'=>$Title, 'date'=>$Date, 'type'=>$Type);
		$exist = $this->api_model->checkExists('calendar', $where);
		if(!$exist){
			$data = array(
				'user_id'		=> $user_id,
				'title'			=> $Title,
				'date'			=> $Date,
				'description'	=> $Description,
				'repeat_this'	=> $Repeat,
				'type'			=> $Type
			);
			$save = $this->api_model->SaveData('calendar', $data);
			if($save){
				$array = array(
					'status' => '1',
					'message' => $Type.' added'
				);
			}else{
				$array = array(
					'status' => '0',
					'message' => 'Server issue'
				);
			}
		}else{
			$array = array(
				'status' => '0',
				'message' => 'Already added'
			);
		}
		
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function GetEventDetails(){
		$id = trim($this->input->post('id'));
		$where = array('id'=>$id);
		$getdata = $this->api_model->SelectField('calendar', $where, '*')->row();
		if($getdata){
			$array = array(
				'status' => true,
				'message' => $getdata
			);
		}else{
			$array = array(
				'status' => false,
				'message' => 'Event not found'
			);
		}
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function UpdateBACT(){
		$id			= trim($this->input->post('baid'));
		$Title 		= trim($this->input->post('baTitle'));
		$Date		= trim($this->input->post('baDate'));
		$Description= trim($this->input->post('baDescription'));
		$Repeat		= trim($this->input->post('baRepeat'));

		$data = array(
			'title'			=> $Title,
			'date'			=> $Date,
			'description'	=> $Description,
			'repeat_this'	=> $Repeat
		);
		$where = array('id'=>$id);
		$save = $this->api_model->SaveData('calendar', $data, $where);
		if($save){
			$array = array(
				'status' => '1',
				'message' => 'Updated details',
				'data'	=> array('id'=>$id, 'title'=>$Title, 'dm'=>date('d M', strtotime($Date)), 'date'=>date('d', strtotime($Date)), 'month'=>date('F', strtotime($Date)), 'description'=>$Description, )
			);
		}else{
			$array = array(
				'status' => '0',
				'message' => 'Server issue'
			);
		}
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function DeleteEvent(){
		$id = trim($this->input->post('id'));
		$where = array('id'=>$id);
		$getdata = $this->api_model->DeleteData('calendar', $where, '');
		if($getdata){
			$array = array(
				'status' => true,
				'message' => 'Event deleted'
			);
		}else{
			$array = array(
				'status' => false,
				'message' => 'Server issue'
			);
		}
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function SaveCreditDebit(){
		$Type			= trim($this->input->post('cdType'));
		$Date			= trim($this->input->post('cdDate'));
		$Bank			= trim($this->input->post('cdBank'));
		$Amount			= trim($this->input->post('cdAmount'));
		$Perticular		= trim($this->input->post('cdPerticular'));
		$PerticularType	= trim($this->input->post('cdPerticularType'));
		$cdKaraz		= $this->input->post('cdKaraz');
		$cdKarazuser	= trim($this->input->post('cdKarazuser'));
		$user_id 		= $this->session->userdata('user_data')->id;

		$where = array('bank'=>$Bank, 'date'=>$Date, 'type'=>$Type, 'amount'=>$Amount, 'perticular'=>$Perticular);
		$exist = $this->api_model->checkExists('wallet', $where);
		if(!$exist){
			$data = array(
				'user_id'		=> $user_id,
				'bank'			=> $Bank,
				'date'			=> $Date,
				'type'			=> $Type,
				'amount'		=> $Amount,
				'perticular'	=> $Perticular,
				'perticular_type' => $PerticularType
			);
			if($cdKaraz == 1){
				if($cdKarazuser != ''){
					$data['karaz'] 		= $cdKaraz;
					$data['karaz_user'] = $cdKarazuser;
				}else{
					$array = array(
						'status' => '0',
						'message' => 'Name of Person required'
					);
					goto end;
				}
			}
			$save = $this->api_model->SaveData('wallet', $data);
			if($save){
				$array = array(
					'status' => '1',
					'message' => $Type.' added'
				);
			}else{
				$array = array(
					'status' => '0',
					'message' => 'Server issue'
				);
			}
		}else{
			$array = array(
				'status' => '0',
				'message' => 'Already added'
			);
		}
		end:
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function GetTransactionDetails(){
		$id = trim($this->input->post('id'));
		$where = array('id'=>$id);
		$getdata = $this->api_model->SelectField('wallet', $where, '*')->row();
		if($getdata){
			$array = array(
				'status' => true,
				'message' => $getdata
			);
		}else{
			$array = array(
				'status' => false,
				'message' => 'Transaction not found'
			);
		}
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function UpdateTransaction(){
		$id				= trim($this->input->post('cdid'));
		$Date			= trim($this->input->post('cdDate'));
		$Type			= trim($this->input->post('cdType'));
		$Bank			= trim($this->input->post('cdBank'));
		$Amount			= trim($this->input->post('cdAmount'));
		$Perticular		= trim($this->input->post('cdPerticular'));
		$PerticularType	= trim($this->input->post('cdPerticularType'));
		$cdKaraz		= $this->input->post('cdKaraz');
		$cdKarazuser	= trim($this->input->post('cdKarazuser'))?: '';

		$data = array(
			'bank'			=> $Bank,
			'date'			=> $Date,
			'type'			=> $Type,
			'amount'		=> $Amount,
			'perticular'	=> $Perticular,
			'perticular_type' => $PerticularType
		);
		if($cdKaraz == 1){
			if($cdKarazuser != ''){
				$data['karaz'] 		= $cdKaraz;
				$data['karaz_user'] = $cdKarazuser;
			}else{
				$array = array(
					'status' => '0',
					'message' => 'Name of Person required'
				);
				goto end;
			}
		}else{
			$data['karaz'] 		= 0;
			$data['karaz_user'] = NULL;
		}
		$where = array('id'=>$id);
		$save = $this->api_model->SaveData('wallet', $data, $where);
		if($save){
			$array = array(
				'status' => '1',
				'message' => 'Updated details',
				'data'	=> array('id'=>$id, 'date'=>date('d-m-Y', strtotime($Date)), 'amount'=>$Amount, 'perticular'=>$Perticular, 'perticular_type' => $PerticularType)
			);
		}else{
			$array = array(
				'status' => '0',
				'message' => 'Server issue'
			);
		}
		end:
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}

	public function DeleteTransaction(){
		$id = trim($this->input->post('id'));
		$where = array('id'=>$id);
		$getdata = $this->api_model->DeleteData('wallet', $where, '');
		if($getdata){
			$array = array(
				'status' => true,
				'message' => 'Transaction deleted'
			);
		}else{
			$array = array(
				'status' => false,
				'message' => 'Server issue'
			);
		}
		$this->output->set_content_type('application/json')->set_output(json_encode($array));
	}
}
